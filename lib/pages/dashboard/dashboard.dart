// 本文件是基于 proto 协议定义（full.proto）和 Dart AOT 反汇编痕迹
// （asm/myapp_mobile/pages/dashboard/dashboard.dart）重建的"我"/个人中心首屏，
// 不是对原 APK 的逐字节还原。反汇编注释、asm 片段均未照抄，仅提取了：类名
// （DashboardPage / _DashboardPageState）、UI 大致结构（顶部"ID："展示 +
// 一个 `_buildLeftView` 方法 + "修改头像"/"修改昵称"/"添加好友"/"创建群聊"/
// "创建机器人"几个入口）、调用链（各入口通过
// `Navigator.push(MaterialPageRoute(...))` 跳转到对应页面）。
//
// TODO(rebuild): 反汇编里能确认"添加好友"是这个页面的一个入口（和"创建群聊"
// "创建机器人"并列的按钮），但对应的好友申请页面不在本次任务范围内
// （CONTRACT.md 第 7 节列出的 6 个 dashboard 页面里没有它，应该属于
// `pages/contacts/` 目录，由其它子任务负责），这里先用 TODO + Toast 占位，
// 不跳转到一个还不存在的页面。设置入口（齿轮图标跳 `SettingPage`）反汇编
// 截取范围里没有直接看到，但 CONTRACT 要求 6 个页面互相可达，这里在 AppBar
// 加了一个齿轮按钮作为合理的导航入口。

import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/dashboard/create_bot.dart';
import 'package:myapp_mobile/pages/dashboard/create_group.dart';
import 'package:myapp_mobile/pages/dashboard/edit_user_avatar.dart';
import 'package:myapp_mobile/pages/dashboard/edit_user_info.dart';
import 'package:myapp_mobile/pages/dashboard/setting.dart';
import 'package:myapp_mobile/proto/user.pb.dart';

/// "我"页 / 个人中心首屏。
///
/// 对应反汇编 `pages/dashboard/dashboard.dart` 的 `DashboardPage`
/// （`StatefulWidget`）。
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final StreamSubscription<dynamic> _eventSubscription;

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _refreshUserInfo();
    // 监听 create_bot / create_group / edit_user_* 页面提交成功后广播的
    // "dashboardReloadHomeData" 事件，收到后重新拉取用户信息。
    _eventSubscription = Global.eventBus.on<TransEvent>().listen((
      TransEvent event,
    ) {
      if (event.type == 'dashboardReloadHomeData') {
        _refreshUserInfo();
      }
    });
  }

  @override
  void dispose() {
    _eventSubscription.cancel();
    super.dispose();
  }

  /// 拉取最新的用户信息，刷新页面上的头像/昵称展示。
  ///
  /// 对应反汇编里本页面初始化/收到刷新事件时调用 `NetDio.getUserInfoApi`
  /// 的痕迹。
  Future<void> _refreshUserInfo() async {
    setState(() => _loading = true);
    try {
      final UserInfoResponse response = await NetDio.instance.getUserInfoApi();
      if (response.hasUser()) {
        Global.userInfo = response.user;
      }
    } catch (e) {
      // TODO(rebuild): 反汇编里没能确认初始化拉取用户信息失败时的具体 UI
      // 反馈（弹窗/静默），这里选择静默失败，保留页面上已有的
      // `Global.userInfo` 展示，避免给用户编造一个没验证过的错误提示样式。
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _goCreateGroup() async {
    await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const CreateGroupPage()),
    );
  }

  Future<void> _goCreateBot() async {
    await Navigator.of(context).push<dynamic>(
      MaterialPageRoute<dynamic>(builder: (_) => const CreateBotPage()),
    );
  }

  Future<void> _goEditAvatar() async {
    await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const EditUserAvatarPage()),
    );
  }

  Future<void> _goEditNickname() async {
    await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const EditUserInfoPage()),
    );
  }

  void _goAddFriend() {
    // TODO(rebuild): 见文件头说明——"添加好友"页面不在本次任务范围内。
    BotToast.showText(text: '添加好友功能尚未接入');
  }

  void _goSetting() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const SettingPage()),
    );
  }

  /// 左侧（头像 + 昵称 + ID）展示区。
  ///
  /// 对应反汇编里的 `_buildLeftView`。
  Widget _buildLeftView() {
    final User user = Global.userInfo;
    return Row(
      children: <Widget>[
        GestureDetector(
          onTap: _goEditAvatar,
          child: ChatWidgets.buildAvatarWithSizeWidget(user.avatarUrl, 56),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              GestureDetector(
                onTap: _goEditNickname,
                child: Text(
                  user.nickname.isEmpty ? '修改昵称' : user.nickname,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'ID：${user.userId}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEntryItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 22, color: Colors.grey.shade700),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我'),
        actions: <Widget>[
          // 图标码点 0xe57f（objs.txt: Obj!IconData@896671）直接还原，不猜测
          // 对应的具名 Icons.xxx 常量——之前用的 Icons.settings_outlined 是
          // 猜的，codepoint 对不上真实证据。
          IconButton(
            icon: const Icon(IconData(0xe57f, fontFamily: 'MaterialIcons')),
            onPressed: _goSetting,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshUserInfo,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: _buildLeftView(),
            ),
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: <Widget>[
                  _buildEntryItem(
                    icon: Icons.person_add_alt_outlined,
                    label: '添加好友',
                    onTap: _goAddFriend,
                  ),
                  const Divider(height: 1),
                  _buildEntryItem(
                    icon: Icons.group_add_outlined,
                    label: '创建群聊',
                    onTap: _goCreateGroup,
                  ),
                  const Divider(height: 1),
                  _buildEntryItem(
                    icon: Icons.smart_toy_outlined,
                    label: '创建机器人',
                    onTap: _goCreateBot,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
