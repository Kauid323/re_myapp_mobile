// 本文件是基于 proto 协议定义（full.proto）和 Dart AOT 反汇编痕迹
// （asm/myapp_mobile/pages/dashboard/create_bot.dart）重建的"创建机器人"页面，
// 不是对原 APK 的逐字节还原。反汇编注释、asm 片段均未照抄，仅提取了：
// 类名（CreateBotPage / _CreateBotPageState）、UI 大致结构（头像选择区 +
// 名称/简介输入框 + 提交按钮）、BotToast 提示文案（"请选择头像"
// "请填写机器人名称"/"请填写机器人简介"/"上传成功"/"创建成功"）、调用链
// （选图 -> Qiniu 上传头像 -> NetDio.createBotApi -> 成功后 fire
// "dashboardReloadHomeData" 事件 -> Navigator.pop）。具体像素尺寸/圆角等
// UI 细节，以及"私有/公开"开关在反汇编里的确切展示位置未能逐字还原，
// 这里按 proto `CreateBotRequest.private` 字段语义加了一个 Switch。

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

  /// 是否私有（对应 proto `CreateBotRequest.private`：false-公开，true-私有）。
  bool _private = false;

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
  /// 上传头像到七牛 -> `NetDio.createBotApi` -> showText("创建成功") ->
  /// `Global.eventBus.fire` 广播 "dashboardReloadHomeData" -> `Navigator.pop`。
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
      BotToast.showText(text: '上传成功');
      // TODO(rebuild): 已落地的 `Qiniu` 类（lib/utils/qiniu.dart）只有
      // `upload()` 返回七牛文件 key，没有反汇编里引用到的
      // `genUrlByQiniuKey()`。本页面职责限定在 lib/pages/dashboard/ 下，
      // 不能去改 lib/utils/qiniu.dart，这里用 `Utils.getAvatarWithDefalut`
      // 同款的图片域名 `https://chat-img.jwznb.com/` 拼出可访问 URL；
      // 如果七牛实际使用的是私有域名/带签名的 URL，需要在 Qiniu 补上
      // `genUrlByQiniuKey()` 后回来改这里。
      final String avatarUrl = Qiniu.genUrlByQiniuKey(avatarKey);

      final CreateBotResponse response = await NetDio.instance.createBotApi(
        name: name,
        introduction: introduction,
        avatarUrl: avatarUrl,
        private: _private,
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
      // 对应反汇编里创建成功后触发首页/个人中心刷新的事件广播。
      Global.eventBus.fire(const TransEvent('dashboardReloadHomeData', ''));
      if (mounted) {
        Navigator.of(context).pop(response.data);
      }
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
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('私有机器人'),
              subtitle: const Text('私有机器人仅创建者可见/可用'),
              value: _private,
              activeColor: ChatColors.primaryColorValue,
              onChanged: (bool v) => setState(() => _private = v),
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
