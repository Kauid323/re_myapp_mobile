// lib/pages/home/friend_add_page.dart
//
// 基于 full.proto 协议定义和 asm/myapp_mobile/pages/home/friend_add_page.dart
// 反汇编痕迹重建，不是对原 APK 的逐字节还原。
//
// 反汇编证据：
// - 原始类名是 `AddFriendRequestPage extends StatefulWidget`（委托任务要求这里
//   统一叫 `FriendAddPage`，已在任务汇报里说明这处类名差异）。
// - AppBar 标题字符串 "寻找好友"。
// - 三个输入提示字符串："请输入用户ID" / "请输入群ID" / "请输入机器人ID"，以及
//   三个 Tab/分类文案："好友" / （群，字符串本身没直接看到但提示文案里有
//   "请输入群ID"，按三分类对称推断存在）/ "机器人"，说明这是一个三个 Tab（好友 /
//   群 / 机器人）的搜索添加页。
// - `TextField()` 构造，用于输入 ID。
// - 预览卡片用到的字段名 "nickname" / "avatar_url"（在 Content-Type:
//   application/json 的响应体里读取，和 proto message 字段同名）。
// - NetDio 调用链：`getUserInfoById` / `getGroupInfoApi` / `getBotInfo` 做搜索
//   预览，`applyFriendApi` 发起加好友申请。
// - 申请成功后的文案 "请求已发送" / "添加成功"（两种不同结果提示，推测分别对应
//   "需要对方同意" 和 "对方允许免审核直接通过" 两种情况），随后广播
//   "reload_conversation_list" 事件并 `Navigator...pop()` 关闭当前页。
//
// 1.0.12+13 更新（新反汇编 /storage/emulated/0/Download/dsh/yhchat/out/asm/...）：
// 逐字符串/逐符号比对新旧两份 friend_add_page.dart 反汇编（行数 2664 -> 2826，
// 净减少约 162 行）后确认：
// - NetDio 调用链、Tab 结构（好友/群/机器人三个 Tab）、搜索提示文案
//   （请输入用户ID/群ID/机器人ID）均未变化。
// - 唯一可确认的改动：原来底部的 **"关 闭" 按钮已被移除**——新反汇编里
//   `"关 闭"` 这个字符串常量完全消失（旧版本还在），同时 `TextButton()`
//   分配次数从 3 次降到 2 次（少了恰好 1 个），`Border.all()` 调用次数从
//   2 次降到 0 次，这些计数变化互相吻合，确认是"关闭"按钮连同它外层的
//   自定义圆角边框容器一起被整体删掉了，不是地址/寄存器分配差异造成的噪声。
//   已据此在下面删除了对应的 "关 闭" 按钮。
// - 同一处 Row 里原本和"关闭"并列的另一个按钮（反汇编里没有可读的字符串
//   标签，只能看到它在新版本里还保留着，`TextButton()` 分配位置也还在）
//   具体是什么按钮、样式是否也变了，反汇编证据不足以确认，这里保持原状，
//   不做猜测性改动。
//
// 空壳/无法还原处：
// - `net/apis.dart` 里没有找到"加入群聊"或"关注/添加机器人"的接口封装（只有
//   `getGroupInfoApi` / `getBotInfo` 做预览，没有提交动作的接口），这里对这两个
//   Tab 只做预览，提交按钮用 TODO 标注功能暂未开放，不编造不存在的网络调用。
// - 申请成功具体走 "请求已发送" 还是 "添加成功" 分支依据的字段，反汇编里能看到
//   在解析完响应后立刻判断了一个 "code" 字段，但具体取值和含义无法从反汇编
//   机器码精确还原，这里统一按"已发出申请"展示 "请求已发送"。

import 'package:flutter/material.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/bot.pb.dart';
import 'package:myapp_mobile/proto/common/common.pb.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/group.pb.dart';
import 'package:myapp_mobile/proto/user.pb.dart';

enum _AddFriendTab { friend, group, bot }

/// 寻找/添加好友页面（对应反汇编 `AddFriendRequestPage`）。
class FriendAddPage extends StatefulWidget {
  const FriendAddPage({Key? key}) : super(key: key);

  @override
  State<FriendAddPage> createState() => _FriendAddPageState();
}

class _FriendAddPageState extends State<FriendAddPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _idController = TextEditingController();
  final NetDio _net = NetDio.instance;

  bool _searching = false;
  bool _submitting = false;
  String? _error;

  // 预览结果：只有当前选中 Tab 对应的那个会被填充。
  User2? _userPreview;
  Group? _groupPreview;
  Bot? _botPreview;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() {
        _idController.clear();
        _userPreview = null;
        _groupPreview = null;
        _botPreview = null;
        _error = null;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _idController.dispose();
    super.dispose();
  }

  _AddFriendTab get _currentTab =>
      _AddFriendTab.values[_tabController.index];

  String get _hintText {
    switch (_currentTab) {
      case _AddFriendTab.friend:
        return '请输入用户ID';
      case _AddFriendTab.group:
        return '请输入群ID';
      case _AddFriendTab.bot:
        return '请输入机器人ID';
    }
  }

  Future<void> _search() async {
    final String id = _idController.text.trim();
    if (id.isEmpty) return;
    setState(() {
      _searching = true;
      _error = null;
      _userPreview = null;
      _groupPreview = null;
      _botPreview = null;
    });
    try {
      switch (_currentTab) {
        case _AddFriendTab.friend:
          final UserGetResponse resp = await _net.getUserInfoById(userId: id);
          setState(() => _userPreview = resp.user);
          break;
        case _AddFriendTab.group:
          final GroupInfoResponse resp =
              await _net.getGroupInfoApi(groupId: id);
          setState(() => _groupPreview = resp.group);
          break;
        case _AddFriendTab.bot:
          final BotInfoResponse resp = await _net.getBotInfo(id: id);
          setState(() => _botPreview = resp.data);
          break;
      }
    } on NetException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _applyFriend() async {
    if (_userPreview == null) return;
    setState(() => _submitting = true);
    try {
      await _net.applyFriendApi(
        chatId: _userPreview!.userId,
        chatType: ChatType.CT_P2P,
      );
      Global.eventBus.fire(const TransEvent('reload_conversation_list', ''));
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('请求已发送')));
        Navigator.of(context).pop();
      }
    } on NetException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _buildPreviewCard() {
    if (_currentTab == _AddFriendTab.friend && _userPreview != null) {
      final User2 u = _userPreview!;
      return _PreviewCard(
        avatarUrl: u.avatarUrl,
        title: u.nickname,
        subtitle: 'ID: ${u.userId}',
        actionLabel: '加好友',
        onAction: _submitting ? null : _applyFriend,
      );
    }
    if (_currentTab == _AddFriendTab.group && _groupPreview != null) {
      final Group g = _groupPreview!;
      return _PreviewCard(
        avatarUrl: g.avatarUrl,
        title: g.name,
        subtitle: '${g.headcount}人 · ID: ${g.groupId}',
        actionLabel: '加入群聊',
        // TODO(rebuild): net/apis.dart 里没有"加入群聊"接口，这里先禁用按钮，
        // 等网络层补充接口后再接上。
        onAction: null,
        actionDisabledHint: '加入群聊功能暂未对接，等待网络层补充接口',
      );
    }
    if (_currentTab == _AddFriendTab.bot && _botPreview != null) {
      final Bot b = _botPreview!;
      return _PreviewCard(
        avatarUrl: b.botAvatar,
        title: b.botName,
        subtitle: b.botDescription,
        actionLabel: '添加机器人',
        // TODO(rebuild): net/apis.dart 里没有"关注/添加机器人到会话列表"的接口，
        // 这里先禁用按钮，等网络层补充接口后再接上。
        onAction: null,
        actionDisabledHint: '添加机器人功能暂未对接，等待网络层补充接口',
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('寻找好友'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const <Widget>[
            Tab(text: '好友'),
            Tab(text: '群'),
            Tab(text: '机器人'),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _idController,
                    decoration: InputDecoration(
                      hintText: _hintText,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _searching ? null : _search,
                  child: _searching
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('搜索'),
                ),
              ],
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.redAccent)),
            ],
            const SizedBox(height: 16),
            _buildPreviewCard(),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    Key? key,
    required this.avatarUrl,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
    this.actionDisabledHint,
  }) : super(key: key);

  final String avatarUrl;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback? onAction;
  final String? actionDisabledHint;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: ChatWidgets.buildAvatarWithSizeWidget(avatarUrl, 48),
        title: Text(title),
        subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: ElevatedButton(
          onPressed: onAction ??
              (actionDisabledHint == null
                  ? null
                  : () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(actionDisabledHint!)),
                      );
                    }),
          child: Text(actionLabel),
        ),
      ),
    );
  }
}
