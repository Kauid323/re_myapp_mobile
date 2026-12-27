// 本文件是基于 proto 协议定义（full.proto）和 Dart AOT 反汇编痕迹重建的
// "修改昵称"页面，不是对原 APK 的逐字节还原。反汇编注释、asm 片段均未照抄。
//
// TODO(rebuild): 反汇编里这个页面类名叫 "修改昵称"，但文件名是
// edit_user_info.dart；CONTRACT.md 第 7 节把它列为通用的"编辑用户信息"页面。
// 目前只确认了昵称这一个输入框和 `editUserNicknameApi` 这一个接口调用，没有
// 看到反汇编里有其它字段（比如签名/性别）对应的输入控件或接口，所以这里只做
// 昵称编辑；如果以后发现原页面还编辑了别的字段，需要补充。
//
// 1.0.12+13 更新（对比新反汇编 out/asm/.../edit_user_info.dart 与旧版的
// 差异，-142 行）：修改成功后不再广播 `dashboardReloadHomeData` 事件，
// 改成和 edit_user_avatar.dart 一样调用 `ref.refresh(userProvider)`——详见
// edit_user_avatar.dart 文件头的说明，两处是同一次改动。

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:myapp_mobile/common/constants_colors.dart';
import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/my_home.dart' show userProvider;
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/user.pb.dart';

/// 修改昵称（用户信息）页面。
///
/// 对应反汇编 `pages/dashboard/edit_user_info.dart` 的
/// `EditUserInfoPage`（`ConsumerStatefulWidget`）。
class EditUserInfoPage extends ConsumerStatefulWidget {
  const EditUserInfoPage({super.key});

  @override
  ConsumerState<EditUserInfoPage> createState() => _EditUserInfoPageState();
}

class _EditUserInfoPageState extends ConsumerState<EditUserInfoPage> {
  late final TextEditingController _nicknameController =
      TextEditingController(text: Global.userInfo.nickname);

  bool _submitting = false;

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  /// 提交修改昵称。
  ///
  /// 对应反汇编里的提交流程：showLoading -> `NetDio.editUserNicknameApi` ->
  /// closeAllLoading -> showText("修改成功") / 失败态提示。
  Future<void> _submit() async {
    final String nickname = _nicknameController.text.trim();
    if (nickname.isEmpty) {
      BotToast.showText(text: '请填写昵称');
      return;
    }
    if (nickname == Global.userInfo.nickname) {
      Navigator.of(context).pop();
      return;
    }

    setState(() => _submitting = true);
    final CancelFunc cancelLoading = BotToast.showLoading();
    try {
      final UserEditResponse response =
          await NetDio.instance.editUserNicknameApi(nickname: nickname);
      if (response.header.code != CodeStatus.CS_SUCCESS) {
        BotToast.showText(
          text: response.header.message.isNotEmpty
              ? response.header.message
              : '修改失败',
        );
        return;
      }

      Global.userInfo = Global.userInfo.clone()..nickname = nickname;
      BotToast.showText(text: '修改成功');
      // 1.0.12+13：改成刷新 Riverpod 的 userProvider，而不是广播 eventBus
      // 事件；详见 edit_user_avatar.dart 文件头的说明。
      ref.refresh(userProvider);
      if (mounted) {
        Navigator.of(context).pop(nickname);
      }
    } catch (e) {
      BotToast.showText(text: '修改失败: $e');
    } finally {
      cancelLoading();
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('修改昵称')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _nicknameController,
              maxLength: 20,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '昵称',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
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
                    : const Text('保存'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
