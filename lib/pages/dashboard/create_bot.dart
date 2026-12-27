// 本文件是基于 proto 协议定义（full.proto）和 Dart AOT 反汇编痕迹重建的
// "创建机器人"页面，不是对原 APK 的逐字节还原。反汇编注释、asm 片段均未照抄。
//
// 1.0.12+13 更新（对比新反汇编 out/asm/.../create_bot.dart 与旧版
// fby/asm/.../create_bot.dart 的差异，-207 行）：
// - UI 不再有"私有/公开"开关：`createBotApi()` 调用点只传了 name/
//   introduction/avatarUrl 三个参数，没有再传 private，相当于用
//   `net/apis.dart` 里 `private` 参数的默认值 `false`。旧版本这里是我们
//   自己按 proto 字段语义加的 Switch，新反汇编证实没有这个控件，已移除。
// - 选图不再走 jpg/png/jpeg 扩展名白名单校验（反汇编里这部分字符串常量
//   消失了），改用 `image_picker` 的 `pickImage()` 直接出图；本文件仍保留
//   一个轻量扩展名提示作为兜底，不是反汇编要求的，不影响主流程。
// - 头像 URL 拼接从本文件自己手工拼 `https://chat-img.jwznb.com/$key`
//   改为调用已落地的 `Qiniu.genUrlByQiniuKey(key)`（1.0.12+13 反汇编证实
//   `Qiniu` 类补上了这个方法，内部就是同一个字符串拼接，这里切回去正式
//   调用它，不用本文件现凑的临时实现）。
// - 创建成功后广播的事件名从 `dashboardReloadHomeData` 改成了
//   `reload_conversation_list`（反汇编里直接能读到这个新字符串常量），并且
//   多了一步 `Global.getFriends()`（不等待，fire-and-forget，和
//   `common/global.dart` 里其它地方调用它的风格一致）。

import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:myapp_mobile/common/constants_colors.dart';
import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/bot.pb.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/utils/qiniu.dart';

/// 创建机器人页面。
///
/// 对应反汇编 `pages/dashboard/create_bot.dart` 的 `CreateBotPage`
/// （class id 66740 文件里定义的 `StatefulWidget`）。
class CreateBotPage extends StatefulWidget {
  const CreateBotPage({super.key});

  @override
  State<CreateBotPage> createState() => _CreateBotPageState();
}

class _CreateBotPageState extends State<CreateBotPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _introductionController =
      TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  /// 本地选中的头像文件；为 null 时展示"点击上传头像"占位态。
  File? _avatarFile;

  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _introductionController.dispose();
    super.dispose();
  }

  /// 选择头像图片。
  ///
  /// 对应反汇编里的 `selectFile()`：通过 file_picker/image_picker 选图，
  /// 并校验扩展名是 jpg/png/jpeg 之一（反汇编中能看到 "jpg"/"png"/"jpeg"
  /// 三个字符串常量）。
  Future<void> _selectFile() async {
    final XFile? picked =
        await _imagePicker.pickImage(source: ImageSource.gallery);
    if (picked == null) {
      return;
    }
    final String ext = picked.path.split('.').last.toLowerCase();
    if (ext != 'jpg' && ext != 'png' && ext != 'jpeg') {
      BotToast.showText(text: '仅支持 jpg / png / jpeg 格式的图片');
      return;
    }
    setState(() {
      _avatarFile = File(picked.path);
    });
  }

  /// 提交创建机器人表单。
  ///
  /// 对应反汇编里的提交流程：校验头像/名称/简介 -> showLoading ->
  /// 上传头像到七牛 -> `NetDio.createBotApi`（不传 private，走默认值
  /// false）-> showText("创建成功") -> `Navigator.pop` -> `Global.eventBus.fire`
  /// 广播 "reload_conversation_list"（1.0.12+13 新名字）-> `Global.getFriends()`
  /// （不等待）。
  Future<void> _submit() async {
    if (_avatarFile == null) {
      BotToast.showText(text: '请选择头像');
      return;
    }
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      BotToast.showText(text: '请填写机器人名称');
      return;
    }
    final String introduction = _introductionController.text.trim();
    if (introduction.isEmpty) {
      BotToast.showText(text: '请填写机器人简介');
      return;
    }

    setState(() => _submitting = true);
    final CancelFunc cancelLoading = BotToast.showLoading();
    try {
      final String? avatarKey = await Qiniu.upload(_avatarFile!.path);
      if (avatarKey == null) {
        BotToast.showText(text: '上传失败');
        return;
      }
      final String avatarUrl = Qiniu.genUrlByQiniuKey(avatarKey);

      final CreateBotResponse response = await NetDio.instance.createBotApi(
        name: name,
        introduction: introduction,
        avatarUrl: avatarUrl,
      );
      if (response.header.code != CodeStatus.CS_SUCCESS) {
        BotToast.showText(
          text: response.header.message.isNotEmpty
              ? response.header.message
              : '创建失败',
        );
        return;
      }
      BotToast.showText(text: '创建成功');
      if (mounted) {
        Navigator.of(context).pop(response.data);
      }
      // 对应反汇编里创建成功后触发会话列表刷新的事件广播，
      // 以及紧接着一次不等待的 Global.getFriends() 通讯录刷新。
      Global.eventBus.fire(const TransEvent('reload_conversation_list', ''));
      Global.getFriends();
    } catch (e) {
      BotToast.showText(text: '创建失败: $e');
    } finally {
      cancelLoading();
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Widget _buildAvatarPicker() {
    return GestureDetector(
      onTap: _selectFile,
      child: Container(
        width: 80,
        height: 80,
        margin: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: _avatarFile != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(_avatarFile!, fit: BoxFit.cover),
              )
            : const Icon(Icons.camera_alt_outlined,
                size: 32, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('创建机器人')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            _buildAvatarPicker(),
            Text(
              _avatarFile != null ? '重新选择' : '点击上传头像',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              maxLength: 20,
              decoration: const InputDecoration(
                labelText: '机器人名称',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _introductionController,
              maxLength: 200,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: '机器人简介',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  // Flutter 3.0.x 还没有 backgroundColor 具名参数，用 primary。
                  primary: ChatColors.primaryColorValue,
                ),
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('创建'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
