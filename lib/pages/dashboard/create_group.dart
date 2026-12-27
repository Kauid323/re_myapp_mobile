// 本文件是基于 proto 协议定义（full.proto）和 Dart AOT 反汇编痕迹重建的
// "创建群聊"页面，不是对原 APK 的逐字节还原。反汇编注释、asm 片段均未照抄。
//
// 注意：`CreateGroupRequest`（见 lib/proto/group.pb.dart）没有 `private`
// 字段，所以本页面不像创建机器人页面那样有"私有/公开"开关，这是和
// create_bot.dart 的有意差异，不是遗漏。
//
// 1.0.12+13 更新（对比新反汇编 out/asm/.../create_group.dart 与旧版的差异，
// -184 行）：头像 URL 拼接改为调用已落地的 `Qiniu.genUrlByQiniuKey(key)`；
// 创建成功后广播的事件名从 `dashboardReloadHomeData` 改成了
// `reload_conversation_list`，并多了一步不等待的 `Global.getFriends()`——
// 和 create_bot.dart 的改动完全对称。

import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:myapp_mobile/common/constants_colors.dart';
import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/group.pb.dart';
import 'package:myapp_mobile/utils/qiniu.dart';

/// 创建群聊页面。
///
/// 对应反汇编 `pages/dashboard/create_group.dart` 的 `CreateGroupPage`
/// （class id 66741 文件里定义的 `StatefulWidget`）。
class CreateGroupPage extends StatefulWidget {
  const CreateGroupPage({super.key});

  @override
  State<CreateGroupPage> createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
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

  /// 选择头像图片，和 `create_bot.dart::_selectFile` 的反汇编痕迹一致：
  /// 校验扩展名是 jpg/png/jpeg 之一。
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

  /// 提交创建群聊表单。
  ///
  /// 对应反汇编里的提交流程：校验头像/群名称/群简介 -> showLoading ->
  /// 上传头像到七牛 -> `NetDio.createGroupApi` -> 失败时 showText("创建失败")，
  /// 成功时 showText("创建成功") -> `Navigator.pop` -> `Global.eventBus.fire`
  /// 广播 "reload_conversation_list"（1.0.12+13 新名字）-> 不等待的
  /// `Global.getFriends()`。
  Future<void> _submit() async {
    if (_avatarFile == null) {
      BotToast.showText(text: '请选择头像');
      return;
    }
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      BotToast.showText(text: '请填写群名称');
      return;
    }
    final String introduction = _introductionController.text.trim();
    if (introduction.isEmpty) {
      BotToast.showText(text: '请填写群简介');
      return;
    }

    setState(() => _submitting = true);
    final CancelFunc cancelLoading = BotToast.showLoading();
    try {
      final String? avatarKey = await Qiniu.upload(_avatarFile!.path);
      if (avatarKey == null) {
        BotToast.showText(text: '创建失败');
        return;
      }
      final String avatarUrl = Qiniu.genUrlByQiniuKey(avatarKey);

      final CreateGroupResponse response =
          await NetDio.instance.createGroupApi(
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
        Navigator.of(context).pop(response.groupId);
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
      appBar: AppBar(title: const Text('创建群聊')),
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
                labelText: '群聊名称',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _introductionController,
              maxLength: 200,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: '群简介',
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
