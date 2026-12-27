// 本文件是基于已落地真实文件（common/global.dart、net/apis.dart、
// proto/user.pb.dart、utils/websocket.dart、pages/webview.dart、
// pages/my_home.dart）和 Dart AOT 反汇编痕迹重建的"设置"页面，不是对原 APK
// 的逐字节还原。反汇编注释、asm 片段均未照抄。
//
// 1.0.12+13 更新（对比新反汇编 out/asm/.../setting.dart 与旧版的差异，
// +1216 行，是本次改动第二大的文件）：
// - 新增"版本号"展示行：`initState()` 里存一份 `Global.userInfo` 到本地
//   字段，并调用 `_getVersion()`——反汇编证实它是 `PackageInfo.fromPlatform()`
//   异步拿到版本号后 `setState` 回填的，是纯展示，不再像旧实现那样点一下
//   就去调 `checkNewVersion` 弹"已是最新版本"。反汇编里完全没看到
//   `checkNewVersion`/"已是最新版本" 这类痕迹——自动检查新版本现在是
//   `pages/my_home.dart` 的 `_MyHomePageState.initState()` 负责的（见该
//   文件 1.0.12+13 的改动，启动时用 `addPostFrameCallback` 自动检查一次），
//   设置页不用再管这件事，旧版本里的 `_checkNewVersion`/`checkNewVersion`
//   列表项已删除，不是遗漏。
// - 新增"电话"/"邮箱"两个纯展示行：直接读 `_userInfo.phone`/`_userInfo.email`，
//   为空时显示"未绑定"（反汇编里能直接读到这个字符串常量，电话/邮箱两处
//   复用同一个 "未绑定" 字面量）。反汇编里这两行没有挂 `onTap`/`GestureDetector`/
//   `InkWell`，纯展示，不能点进去绑定，这点不是遗漏。
// - 新增"用户协议"/"隐私协议"两个入口，`Navigator.push` 到已经由其它子任务
//   落地的 `lib/pages/webview.dart` 的 `WebViewCustom(url:, title:)`。网址取自
//   `lib/pages/login.dart` 里已经反汇编证实的同款字面量
//   （`https://yunhu.jwzhd.com/support/agreement` /
//   `https://yunhu.jwzhd.com/support/privacy_policy`），不是本文件自己猜的。
// - "退出登录"的收尾逻辑从"退到导航栈第一页"改成了反汇编证实的真实流程：
//   `Global.logout()` -> `WebsocketUtils().disconnect()`（反汇编里对应
//   `Websocket2::stopWebsocket()`，和已落地的 `utils/websocket.dart` 里
//   `WebsocketUtils.disconnect()` 的注释——"对应反汇编
//   Websocket2::stopWebsocket()：先停心跳，再关闭连接"——完全对得上，直接
//   复用）-> `Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(
//   builder: (_) => const MyHomePage()), (route) => false)`，清空整个导航栈
//   回到根路由；`MyHomePage` 会因为 `Global.token` 已经被清空而展示登录/
//   欢迎页，不需要本文件自己再判断去哪个页面。
// - "消息通知" `CupertinoSwitch` 开关逻辑没变，仍然是
//   `Global.saveNotification`。

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:myapp_mobile/common/constants_colors.dart';
import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/pages/my_home.dart' show MyHomePage, userProvider;
import 'package:myapp_mobile/pages/webview.dart' show WebViewCustom;
import 'package:myapp_mobile/proto/user.pb.dart';
import 'package:myapp_mobile/utils/websocket.dart' show WebsocketUtils;

/// 设置页面。
///
/// 对应反汇编 `pages/dashboard/setting.dart` 的 `SettingPage`
/// （`StatefulWidget`）。
class SettingPage extends ConsumerStatefulWidget {
  const SettingPage({super.key});

  @override
  ConsumerState<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends ConsumerState<SettingPage> {
  /// 消息通知开关当前值，初始值取自 [Global.notification]。
  late bool _notificationEnabled = Global.notification;

  /// 应用版本号；拉取完成前为空字符串。
  String _version = '';

  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _getVersion();
  }

  /// 拉取应用版本号，对应反汇编里的 `_getVersion()`：
  /// `PackageInfo.fromPlatform()` -> `setState` 回填 `_version`。
  Future<void> _getVersion() async {
    final PackageInfo info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _version = info.version;
    });
  }

  /// 切换"消息通知"开关。
  ///
  /// 对应反汇编里 `CupertinoSwitch` 的 onChanged -> `Global.saveNotification`
  /// （持久化到 SharedPreferences）。
  Future<void> _onNotificationChanged(bool value) async {
    setState(() => _notificationEnabled = value);
    await Global.saveNotification(value);
  }

  void _openAgreement({required String url, required String title}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => WebViewCustom(url: url, title: title),
      ),
    );
  }

  /// 退出登录。
  ///
  /// 对应反汇编里的真实收尾流程：`Global.logout()` ->
  /// `WebsocketUtils().disconnect()`（停心跳 + 关闭长连接）->
  /// `pushAndRemoveUntil` 回到 `MyHomePage`，清空整个导航栈。
  Future<void> _logout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定要退出登录吗？'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }

    setState(() => _loggingOut = true);
    try {
      await Global.logout();
      WebsocketUtils().disconnect();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil<void>(
          MaterialPageRoute<void>(builder: (_) => const MyHomePage()),
          (Route<dynamic> route) => false,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loggingOut = false);
      }
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Container(
      color: Colors.white,
      child: ListTile(
        title: Text(label),
        trailing: Text(
          value.isEmpty ? '未绑定' : value,
          style: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 修正（2026-12-27，真实反馈）：之前 `_userInfo` 只在 initState 里读了一次
    // `Global.userInfo` 快照——这时 `userProvider` 的异步请求多半还没跑完，
    // `Global.userInfo` 还是登出态的空 `User()`，手机号/邮箱自然显示"未绑定"
    // 且永远不会再刷新。这里改成 `ref.watch(userProvider)`，请求成功后这个
    // 页面会跟着重新 build；请求还没回来之前用 `Global.userInfo` 当前值兜底
    // 显示，避免空白。
    final AsyncValue<User> userAsync = ref.watch(userProvider);
    final User userInfo = userAsync.asData?.value ?? Global.userInfo;
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: <Widget>[
          const SizedBox(height: 8),
          Container(
            color: Colors.white,
            child: ListTile(
              title: const Text('消息通知'),
              trailing: CupertinoSwitch(
                value: _notificationEnabled,
                activeColor: ChatColors.primaryColorValue,
                onChanged: _onNotificationChanged,
              ),
            ),
          ),
          const Divider(height: 1),
          _buildInfoRow('版本号', _version),
          const SizedBox(height: 16),
          _buildInfoRow('电话', userInfo.phone),
          const Divider(height: 1),
          _buildInfoRow('邮箱', userInfo.email),
          const SizedBox(height: 16),
          Container(
            color: Colors.white,
            child: ListTile(
              title: const Text('用户协议'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openAgreement(
                url: 'https://yunhu.jwzhd.com/support/agreement',
                title: '用户协议',
              ),
            ),
          ),
          const Divider(height: 1),
          Container(
            color: Colors.white,
            child: ListTile(
              title: const Text('隐私协议'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openAgreement(
                url: 'https://yunhu.jwzhd.com/support/privacy_policy',
                title: '隐私协议',
              ),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 44,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  // Flutter 3.0.x 的 OutlinedButton.styleFrom 还没有
                  // foregroundColor（3.3 才加入），旧参数名是 primary。
                  primary: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
                onPressed: _loggingOut ? null : _logout,
                child: _loggingOut
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('退出登录'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
