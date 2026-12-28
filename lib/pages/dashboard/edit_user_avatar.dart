// 本文件是基于 proto 协议定义（full.proto）和 Dart AOT 反汇编痕迹重建的
// "修改头像"页面，不是对原 APK 的逐字节还原。反汇编注释、asm 片段均未照抄。
//
// 1.0.12+13 更新（对比新反汇编 out/asm/.../edit_user_avatar.dart 与旧版的
// 差异，+128 行）：
// - 头像 URL 拼接改为调用已落地的 `Qiniu.genUrlByQiniuKey(key)`（反汇编证实
//   这就是 `"https://chat-img.jwznb.com/" + key` 的简单拼接，和本文件之前的
//   临时实现等价，现在切回正式方法）。
// - 修改成功后不再走 `Global.eventBus.fire(TransEvent('dashboardReloadHomeData'))`
//   这条老路：新反汇编里完全没有 eventBus/TransEvent 的痕迹，取而代之的是
//   `ref.refresh(userProvider)`——"我"页头像现在是通过
//   `pages/my_home.dart` 新增的 Riverpod `userProvider`
//   （`AsyncValue<User>`）以 `Consumer`/`ref.watch` 方式展示的，修改头像后
//   只需要 `ref.refresh()` 这个 provider，让它重新请求一次用户信息，
//   `DashboardPage` 的头像会自动跟着刷新，不再需要事件总线广播。
//
// TODO(rebuild): `userProvider` 在 `pages/my_home.dart` 里还没有落地
// （那个文件目前还是旧版"直接调 getUserInfoApi + 不用 Riverpod"的实现，
// 不在本次任务 lib/pages/dashboard/ 的范围内）。这里按反汇编证实的名字/
// 类型（`late final userProvider`，`AsyncValue<User>`）直接 import，
// 等 my_home.dart 那边补上 provider 定义后应该就能编译通过；在那之前本文件
// 单独编译会报"找不到符号 userProvider"。

import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:myapp_mobile/common/constants_colors.dart';
import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/my_home.dart' show userProvider;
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

      // 同步更新内存中的当前用户信息，避免有地方还在直接读 Global.userInfo。
      Global.userInfo = Global.userInfo.clone()..avatarUrl = avatarUrl;
      Global.setAvatarUrl(Global.userInfo.userId, avatarUrl);
      BotToast.showText(text: '修改成功');
      // 1.0.12+13：改成刷新 Riverpod 的 userProvider，而不是广播 eventBus
      // 事件；"我"页头像靠 ref.watch(userProvider) 展示，refresh 一次即可。
      ref.refresh(userProvider);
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
      id: Global.userInfo.userId,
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
