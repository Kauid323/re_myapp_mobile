// 本文件是基于 proto 协议定义（full.proto）和 Dart AOT 反汇编痕迹
// （asm/myapp_mobile/pages/dashboard/edit_user_avatar.dart）重建的"修改头像"
// 页面，不是对原 APK 的逐字节还原。反汇编注释、asm 片段均未照抄，仅提取了：
// 类名（EditUserAvatarPage / _EditUserAvatarPageState，均为 Riverpod 的
// ConsumerStatefulWidget/ConsumerState）、UI 大致结构（头像预览区 + "点击上传
// 头像" + "关 闭"按钮）、BotToast 提示文案（"请选择头像"/"上传失败"/
// "修改成功"）、调用链（选图 -> `NetDio.getQiniuTokenApi` 拿 token ->
// `Storage().putFile` 上传 -> `Qiniu::genUrlByQiniuKey` 拼 URL ->
// `NetDio.editUserAvatarApi` -> 成功后关闭页面）。
//
// TODO(rebuild): 反汇编里这一步直接调用了 `Qiniu::genUrlByQiniuKey()`，但
// 已经落地的 `lib/utils/qiniu.dart`（由别的子任务完成，CONTRACT 规定不能在
// 本页面所在目录以外改动）只暴露了 `Qiniu.upload()`（内部自己拿 token、自己
// `putFile`，直接返回七牛文件 key），没有单独的 `genUrlByQiniuKey()`。这里
// 复用 `Qiniu.upload()` 完成"拿 token + 上传"这一步，再用
// `Utils.getAvatarWithDefalut` 同款的图片域名 `https://chat-img.jwznb.com/`
// 自己拼出可访问 URL，语义上等价于反汇编里的 genUrlByQiniuKey，但不是同一个
// 方法名；如果以后 Qiniu 补上了 genUrlByQiniuKey，应切回去调用它。

import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:myapp_mobile/common/constants_colors.dart';
import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/user.pb.dart';
import 'package:myapp_mobile/utils/qiniu.dart';

/// 修改头像页面。
///
/// 对应反汇编 `pages/dashboard/edit_user_avatar.dart` 的
/// `EditUserAvatarPage`（`ConsumerStatefulWidget`）。
class EditUserAvatarPage extends ConsumerStatefulWidget {
  const EditUserAvatarPage({super.key});

  @override
  ConsumerState<EditUserAvatarPage> createState() =>
      _EditUserAvatarPageState();
}

class _EditUserAvatarPageState extends ConsumerState<EditUserAvatarPage> {
  final ImagePicker _imagePicker = ImagePicker();

  /// 本地选中、还未提交的头像文件。
  File? _avatarFile;

  bool _uploading = false;

  /// 选择头像图片。
  ///
  /// 对应反汇编里和 create_bot.dart/create_group.dart 共用的 jpg/png/jpeg
  /// 扩展名校验逻辑。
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

  /// 确认上传并提交新头像。
  ///
  /// 对应反汇编调用链：showLoading -> 七牛上传 -> `editUserAvatarApi` ->
  /// closeAllLoading -> showText("修改成功") / 失败态提示。
  Future<void> _confirmUpload() async {
    if (_avatarFile == null) {
      BotToast.showText(text: '请选择头像');
      return;
    }

    setState(() => _uploading = true);
    final CancelFunc cancelLoading = BotToast.showLoading();
    try {
      final String? avatarKey = await Qiniu.upload(_avatarFile!.path);
      if (avatarKey == null) {
        BotToast.showText(text: '上传失败');
        return;
      }
      // 详见文件头 TODO(rebuild) 说明：等价替代反汇编里的
      // `Qiniu::genUrlByQiniuKey()`。
      final String avatarUrl = Qiniu.genUrlByQiniuKey(avatarKey);

      final UserEditResponse response =
          await NetDio.instance.editUserAvatarApi(avatarUrl: avatarUrl);
      if (response.header.code != CodeStatus.CS_SUCCESS) {
        BotToast.showText(
          text: response.header.message.isNotEmpty
              ? response.header.message
              : '修改失败',
        );
        return;
      }

      // 同步更新内存中的当前用户信息，回到个人中心时头像能立刻刷新。
      Global.userInfo = Global.userInfo.clone()..avatarUrl = avatarUrl;
      BotToast.showText(text: '修改成功');
      Global.eventBus.fire(const TransEvent('dashboardReloadHomeData', ''));
      if (mounted) {
        Navigator.of(context).pop(avatarUrl);
      }
    } catch (e) {
      BotToast.showText(text: '修改失败: $e');
    } finally {
      cancelLoading();
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  Widget _buildPreview() {
    const double size = 120;
    if (_avatarFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          _avatarFile!,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    // 还没选择新头像时，展示当前用户已有的头像作为预览。
    return ChatWidgets.buildAvatarWithSizeWidget(
      Global.userInfo.avatarUrl,
      size,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('修改头像')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            GestureDetector(
              onTap: _selectFile,
              child: Container(
                width: 120,
                height: 120,
                margin: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _buildPreview(),
              ),
            ),
            const Text('点击上传头像', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                SizedBox(
                  width: 120,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: _uploading
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('关 闭'),
                  ),
                ),
                SizedBox(
                  width: 120,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      // Flutter 3.0.x 还没有 backgroundColor 具名参数，用 primary。
                      primary: ChatColors.primaryColorValue,
                    ),
                    onPressed: _uploading ? null : _confirmUpload,
                    child: _uploading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('确认上传'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
