// 本文件是基于 proto 协议定义（full.proto）和 Dart AOT 反汇编痕迹
// （asm/myapp_mobile/pages/dashboard/setting.dart）重建的"设置"页面，不是对
// 原 APK 的逐字节还原。反汇编注释、asm 片段均未照抄，仅提取了：类名
// （SettingPage / _SettingPageState）、UI 大致结构（"消息通知" +
// `CupertinoSwitch`、"退出登录"按钮）、调用链（退出登录按钮 ->
// `Global.logout()`）。
//
// TODO(rebuild): 反汇编文本里能确认的只有"消息通知"开关和"退出登录"按钮，
// 没有看到版本检查这一项对应的具体 UI 片段（可能在反汇编截取范围之外），
// 但 CONTRACT.md 明确要求本页面要接 `checkNewVersion`，所以这里按"设置页里
// 常见的'检查更新'列表项"的通用做法加了一行，调用链和参数是基于
// `net/apis.dart::checkNewVersion(platform, versionCode)` 的签名 + 当前
// 应用包信息推断出来的，不是从反汇编逐字还原的。

import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:myapp_mobile/common/constants_colors.dart';
import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/net/apis.dart';

/// 设置页面。
///
/// 对应反汇编 `pages/dashboard/setting.dart` 的 `SettingPage`
/// （`StatefulWidget`）。
class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  /// 消息通知开关当前值，初始值取自 [Global.notification]。
  late bool _notificationEnabled = Global.notification;

  bool _checkingVersion = false;
  bool _loggingOut = false;

  /// 切换"消息通知"开关。
  ///
  /// 对应反汇编里 `CupertinoSwitch` 的 onChanged -> `Global.saveNotification`
  /// （持久化到 SharedPreferences）。
  Future<void> _onNotificationChanged(bool value) async {
    setState(() => _notificationEnabled = value);
    await Global.saveNotification(value);
  }

  /// 检查新版本。
  ///
  /// 调用链：读取当前包信息（平台 + 版本号）-> `NetDio.checkNewVersion` ->
  /// 按返回结果提示"已是最新版本"或提示去更新。
  Future<void> _checkNewVersion() async {
    setState(() => _checkingVersion = true);
    final CancelFunc cancelLoading = BotToast.showLoading();
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      final String platform = Platform.isIOS ? 'ios' : 'android';
      final Response response = await NetDio.instance.checkNewVersion(
        platform: platform,
        versionCode: packageInfo.buildNumber,
      );
      final dynamic data = response.data;
      // TODO(rebuild): 反汇编中没能确认 check-version 接口返回体的具体字段
      // 结构（是否有新版本/新版本号/下载地址），这里只做最基础的兼容处理：
      // 能在返回体里找到形如 {"data": {"hasNewVersion": true, ...}} 的结构
      // 就据此提示，找不到就统一提示"已是最新版本"，不编造具体的升级弹窗。
      bool hasNewVersion = false;
      if (data is Map) {
        final dynamic body = data['data'];
        if (body is Map && body['hasNewVersion'] == true) {
          hasNewVersion = true;
        }
      }
      BotToast.showText(text: hasNewVersion ? '发现新版本' : '当前已是最新版本');
    } catch (e) {
      BotToast.showText(text: '检查更新失败: $e');
    } finally {
      cancelLoading();
      if (mounted) {
        setState(() => _checkingVersion = false);
      }
    }
  }

  /// 退出登录。
  ///
  /// 对应反汇编里 `_logout()` -> `Global.logout()`：清空持久化数据 + 重置内存
  /// 里的 token / userInfo。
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
      // TODO(rebuild): 登录页 `pages/login.dart` 还不在本次任务范围内
      // （由其它子任务负责），这里先退回到导航栈的第一个页面；等登录页落地
      // 后，应改成 `Navigator.pushAndRemoveUntil` 跳到登录页，并清空整个
      // 导航栈，而不是退回第一页。
      if (mounted) {
        Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
      }
    } finally {
      if (mounted) {
        setState(() => _loggingOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
          Container(
            color: Colors.white,
            child: ListTile(
              title: const Text('检查新版本'),
              trailing: _checkingVersion
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chevron_right),
              onTap: _checkingVersion ? null : _checkNewVersion,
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
