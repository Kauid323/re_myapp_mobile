// lib/pages/home/end_drawer.dart
//
// 基于 full.proto 协议定义和 asm/myapp_mobile/pages/home/end_drawer.dart 反汇编
// 痕迹重建，不是对原 APK 的逐字节还原。
//
// 反汇编证据：
// - 原始类名是 `EndDrawerPage extends StatefulWidget`（委托任务要求这里统一叫
//   `EndDrawer`，已在任务汇报里说明这处类名差异）。
// - `ChatInfo extends Object` 原始大小 0x2c，构造函数复核后能看到 3 个 int64 +
//   3 个字符串共 6 个字段清零/置空（见 ChatInfo 类文档），但没有字段名或语义
//   证据，这里按 `_EndDrawerPageState::getCurrentChatInfo()` 的调用语义——它要
//   同时覆盖群/私聊/机器人三种会话——重建为"当前会话展示用的轻量聚合数据"。
// - `_EndDrawerPageState` 有 `getCurrentChatInfo()` / `getGroupInfo()` /
//   `getBotInfo()` / `getUserInfo()` / `_getCurrentInstructionList()` /
//   `isOwner()` 几个方法，并调用 `NetDio.getGroupInfoApi` / `NetDio.getBotInfo` /
//   `NetDio.getUserInfoById` / `NetDio.getInstructionList` / `NetDio.editGroupApi` /
//   `NetDio.editBotApi` / `NetDio.deleteFriendApi` / `NetDio.stopBotApi`。
// - 字符串常量：删除好友/成员/退出群/用户数/删除机器人/离开/确认停用/停用机器人/
//   确认恢复/恢复机器人/ID: /历史消息/确认删除/images/dashboard/dashboard_camera.png。
// - 单独的 `ConfirmDeleteFriendDialog extends StatelessWidget`，标题"确认停用"、
//   正文 " ?"（这里按语义写成完整的确认文案）。
// - 操作成功后会 `Global.eventBus.fire(...)` 广播 "conversation_list_reload" /
//   "conversation_detail_reload"，再 `Navigator...pop()`。
//
// 空壳/无法还原处：
// - "解散群"：1.0.12+13 新增了 `NetDio.dissmissGroupApi`（v1/group/dismiss-group），
//   已接入 `_leaveOrDismissGroup()`。"加入群/关注机器人"仍然没有找到对应的
//   NetDio 方法，继续用 TODO 标注，不假装已实现。
// - "恢复机器人"在反汇编里有独立字符串，但 `net/apis.dart` 只看到 `stopBotApi`
//   没有 `resumeBotApi`，这里同样用 TODO 标注。
// - 头像右下角相机图标用到的图片资源 `images/dashboard/dashboard_camera.png`
//   按 CONTRACT.md 第 0.3 节不处理二进制资源，这里只用 [Icons.camera_alt] 占位。

import 'package:flutter/material.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/bot.pb.dart';
import 'package:myapp_mobile/proto/common/common.pb.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/group.pb.dart';
import 'package:myapp_mobile/proto/user.pb.dart';

/// 当前会话的轻量聚合信息，供抽屉展示用（对应反汇编里的 `ChatInfo`）。
///
/// 复核结果：原始 `ChatInfo`（class id 592, size 0x2c）确实不是完全的空壳——
/// `_EndDrawerPageState` 的构造函数里有一次默认实例化
/// （`AllocateChatInfoStub -> ChatInfo (size=0x2c)` 后紧跟 6 次 `StoreField`），
/// 完整通读后能看到它初始化了 **6 个字段**：3 个 64 位整型字段（真实偏移
/// 0x8/0x18/0x20，均清零为 `0`）穿插 3 个字符串字段（真实偏移
/// 0x10/0x14/0x28，均置空串 `""`）。但这些 `StoreField` 只有偏移和"是不是压缩
/// 指针"两类信息，反汇编文本里既没有字段名也没有访问点用到字符串字面量/getter
/// 名字能反查出语义（搜了 `getCurrentChatInfo()`/`getGroupInfo()` 等几个调用点，
/// 命中的都是 async 状态机样板代码，不是对 `ChatInfo` 实例字段的直接读取）——
/// 也就是说，字段的**数量和原始类型**现在有证据，但字段的**含义**依然确认不了。
/// 考虑到这 3 int + 3 string 的空壳布局本身不携带语义，且已有的 `group`/`user`/
/// `bot`/`groupBots` 聚合模型是依据 `_EndDrawerPageState` 要同时覆盖群/私聊/
/// 机器人三种会话这一调用语义设计的、服务于当前这些调用方的稳定字段，贸然按
/// "3 个无名 int + 3 个无名字符串"重排字段不会增加准确度，还会牵动已经依赖
/// 这个类的其它文件，所以这里按任务约束不改动已稳定的公共字段/签名，只更新这
/// 段说明使其如实反映复核发现。
class ChatInfo {
  ChatInfo({
    this.group,
    this.user,
    this.bot,
    this.groupBots = const <Bot>[],
  });

  final Group? group;
  final User2? user;
  final Bot? bot;
  final List<Bot> groupBots;
}

/// 右侧抽屉：群成员/用户资料/机器人设置等（对应反汇编 `EndDrawerPage`）。
class EndDrawer extends StatefulWidget {
  const EndDrawer({
    Key? key,
    required this.chatId,
    required this.chatType,
    this.title,
  }) : super(key: key);

  final String chatId;
  final ChatType chatType;
  final String? title;

  @override
  State<EndDrawer> createState() => _EndDrawerState();
}

class _EndDrawerState extends State<EndDrawer> {
  final NetDio _net = NetDio.instance;

  bool _loading = true;
  String? _error;
  ChatInfo? _chatInfo;
  List<GroupMember> _members = <GroupMember>[];
  bool _readHistory = true;

  @override
  void initState() {
    super.initState();
    _loadChatInfo();
  }

  bool get _isGroup => widget.chatType == ChatType.CT_GROUP;
  bool get _isBot => widget.chatType == ChatType.CT_BOT;
  bool get _isP2P => widget.chatType == ChatType.CT_P2P;

  /// 对应反汇编 `_EndDrawerPageState::getCurrentChatInfo()`：按当前会话类型
  /// 分别调用 `getGroupInfo()` / `getUserInfo()` / `getBotInfo()`。
  Future<void> _loadChatInfo() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_isGroup) {
        await _getGroupInfo();
      } else if (_isBot) {
        await _getBotInfo();
      } else {
        await _getUserInfo();
      }
    } on NetException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// 对应反汇编 `_EndDrawerPageState::getGroupInfo()`。
  Future<void> _getGroupInfo() async {
    final GroupInfoResponse resp =
        await _net.getGroupInfoApi(groupId: widget.chatId);
    final GroupMemberListResponse memberResp =
        await _net.getGroupMemberListApi(groupId: widget.chatId, size: 50);
    if (!mounted) return;
    setState(() {
      _chatInfo = ChatInfo(group: resp.group, groupBots: resp.bot);
      _members = memberResp.members;
      _readHistory = resp.group.readHistory.toInt() != 0;
    });
  }

  /// 对应反汇编 `_EndDrawerPageState::getUserInfo()`。
  Future<void> _getUserInfo() async {
    final UserGetResponse resp =
        await _net.getUserInfoById(userId: widget.chatId);
    if (!mounted) return;
    setState(() {
      _chatInfo = ChatInfo(user: resp.user);
    });
  }

  /// 对应反汇编 `_EndDrawerPageState::getBotInfo()`。
  Future<void> _getBotInfo() async {
    final BotInfoResponse resp = await _net.getBotInfo(id: widget.chatId);
    if (!mounted) return;
    setState(() {
      _chatInfo = ChatInfo(bot: resp.data);
    });
    // 对应反汇编 `_EndDrawerPageState::_getCurrentInstructionList()`：拉取当前
    // 机器人可用的指令列表。具体用途（比如展示在面板上）反汇编里是空壳，这里
    // 只负责把数据取回来，暂不展示，留 TODO。
    // TODO(rebuild): 指令列表拉回来之后的具体 UI 展示位置在反汇编里无法定位，
    // 这里先不渲染，只做数据预取，避免引入猜测的 UI。
    try {
      await _net.getInstructionList(botId: widget.chatId);
    } catch (_) {
      // 指令列表拉取失败不影响抽屉主体展示。
    }
  }

  /// 对应反汇编 `_EndDrawerPageState::isOwner()`：群主/机器人创建者才能看到
  /// 编辑/停用/删除等管理操作。
  bool get _isOwner {
    final String myUserId = Global.userInfo.userId;
    if (myUserId.isEmpty) return false;
    if (_isGroup) {
      return _chatInfo?.group?.masterId == myUserId;
    }
    if (_isBot) {
      return _chatInfo?.bot?.createBy == myUserId;
    }
    return false;
  }

  void _fireReloadEvents() {
    Global.eventBus.fire(const TransEvent('conversation_list_reload', ''));
    Global.eventBus.fire(const TransEvent('conversation_detail_reload', ''));
  }

  Future<void> _toggleReadHistory(bool value) async {
    if (!_isGroup) return;
    setState(() => _readHistory = value);
    try {
      await _net.editGroupApi(chatId: widget.chatId, readHistory: value);
      _fireReloadEvents();
    } on NetException catch (e) {
      if (mounted) {
        setState(() => _readHistory = !value);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _deleteFriend() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmDeleteFriendDialog(),
    );
    if (confirmed != true) return;
    try {
      await _net.deleteFriendApi(userId: widget.chatId);
      _fireReloadEvents();
      if (mounted) {
        Navigator.of(context).pop(); // 关闭抽屉
        Navigator.of(context).pop(); // 关闭会话详情页
      }
    } on NetException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _leaveOrDismissGroup() async {
    // 1.0.12+13 新增接口 `NetDio.dissmissGroupApi`（v1/group/dismiss-group），
    // 之前反汇编里确实没有对应方法，如实标注过"暂未对接"；现在接口已经落地，
    // 补上真正的调用。群主/普通成员走同一个接口，文案由 [_isOwner] 决定。
    try {
      await _net.dissmissGroupApi(groupId: widget.chatId);
      _fireReloadEvents();
      if (mounted) {
        Navigator.of(context).pop(); // 关闭抽屉
        Navigator.of(context).pop(); // 关闭会话详情页
      }
    } on NetException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _stopOrResumeBot(bool stop) async {
    if (!stop) {
      // TODO(rebuild): `net/apis.dart` 只有 `stopBotApi`，没有看到对应的"恢复
      // 机器人"接口，反汇编字符串里虽然有"确认恢复"/"恢复机器人"，但没能在
      // `net/apis.dart` 里找到被调用的恢复接口，这里先提示暂未开放。
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('恢复机器人功能暂未对接，等待网络层补充接口')),
      );
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('确认停用'),
        content: const Text('停用机器人后，机器人将无法响应消息，确定要停用吗？'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('确认停用'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _net.stopBotApi(id: widget.chatId);
      _fireReloadEvents();
      if (mounted) _loadChatInfo();
    } on NetException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Widget _buildHeader() {
    String avatarUrl = '';
    String name = widget.title ?? '';
    if (_isGroup) {
      avatarUrl = _chatInfo?.group?.avatarUrl ?? '';
      name = _chatInfo?.group?.name ?? name;
    } else if (_isBot) {
      avatarUrl = _chatInfo?.bot?.botAvatar ?? '';
      name = _chatInfo?.bot?.botName ?? name;
    } else {
      avatarUrl = _chatInfo?.user?.avatarUrl ?? '';
      name = _chatInfo?.user?.nickname ?? name;
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: <Widget>[
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              ChatWidgets.buildAvatarWithSizeWidget(avatarUrl, 72),
              if (_isOwner)
                Positioned(
                  right: -2,
                  bottom: -2,
                  // TODO(rebuild): 原始相机角标用的是
                  // images/dashboard/dashboard_camera.png 资源图，按 CONTRACT
                  // 0.3 节不处理二进制资源，这里用图标占位。
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt,
                        size: 14, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('ID: ${widget.chatId}',
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildGroupSection() {
    final Group? group = _chatInfo?.group;
    return Column(
      children: <Widget>[
        if (group != null && group.introduction.isNotEmpty)
          ListTile(
            title: const Text('群简介'),
            subtitle: Text(group.introduction),
          ),
        ListTile(
          title: const Text('成员'),
          trailing: Text('用户数: ${_members.length}'),
          onTap: () {
            // TODO(rebuild): 反汇编里能看到 "成员" 这一行会展开/跳转成员列表，
            // 但具体成员列表页面在本次任务范围之外（未被要求创建对应文件），
            // 这里用一个简单的底部弹层展示前几位成员，不新增页面文件。
            showModalBottomSheet<void>(
              context: context,
              builder: (_) => ListView(
                children: _members
                    .map((GroupMember m) => ListTile(
                          leading: ChatWidgets.buildAvatarWithSizeWidget(
                              m.user.avatarUrl, 36),
                          title: Text(m.user.nickname),
                          trailing: m.userLevel == 100
                              ? const Text('群主')
                              : (m.userLevel == 2 ? const Text('管理员') : null),
                        ))
                    .toList(),
              ),
            );
          },
        ),
        SwitchListTile(
          title: const Text('历史消息'),
          subtitle: const Text('新成员是否可以查看历史消息'),
          value: _readHistory,
          onChanged: _isOwner ? _toggleReadHistory : null,
        ),
        if (_chatInfo?.groupBots.isNotEmpty ?? false)
          ..._chatInfo!.groupBots.map(
            (Bot bot) => ListTile(
              leading: ChatWidgets.buildAvatarWithSizeWidget(bot.botAvatar, 36),
              title: Text(bot.botName),
              trailing: _isOwner
                  ? IconButton(
                      icon: Icon(
                        bot.isStop.toInt() != 0
                            ? Icons.play_circle_outline
                            : Icons.pause_circle_outline,
                      ),
                      tooltip: bot.isStop.toInt() != 0 ? '恢复机器人' : '停用机器人',
                      onPressed: () =>
                          _stopOrResumeBot(bot.isStop.toInt() == 0),
                    )
                  : null,
            ),
          ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.exit_to_app, color: Colors.redAccent),
          title: Text(_isOwner ? '解散群' : '退出群',
              style: const TextStyle(color: Colors.redAccent)),
          onTap: _leaveOrDismissGroup,
        ),
      ],
    );
  }

  Widget _buildP2PSection() {
    return Column(
      children: <Widget>[
        const Divider(),
        ListTile(
          leading: const Icon(Icons.person_remove, color: Colors.redAccent),
          title: const Text('删除好友', style: TextStyle(color: Colors.redAccent)),
          onTap: _deleteFriend,
        ),
      ],
    );
  }

  Widget _buildBotSection() {
    final Bot? bot = _chatInfo?.bot;
    return Column(
      children: <Widget>[
        if (bot != null && bot.botDescription.isNotEmpty)
          ListTile(
            title: const Text('机器人简介'),
            subtitle: Text(bot.botDescription),
          ),
        if (_isOwner) ...<Widget>[
          const Divider(),
          ListTile(
            leading: Icon(
              (bot?.isStop.toInt() ?? 0) != 0
                  ? Icons.play_circle_outline
                  : Icons.pause_circle_outline,
            ),
            title: Text((bot?.isStop.toInt() ?? 0) != 0 ? '恢复机器人' : '停用机器人'),
            onTap: () => _stopOrResumeBot((bot?.isStop.toInt() ?? 0) == 0),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
            title: const Text('删除机器人', style: TextStyle(color: Colors.redAccent)),
            onTap: () async {
              final bool? confirmed = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('确认删除'),
                  content: const Text('删除后将无法恢复，确定要删除这个机器人吗？'),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('取消'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('删除'),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                // TODO(rebuild): `net/apis.dart` 里没有专门的"删除机器人"接口
                // （只有 editBotApi / stopBotApi），反汇编字符串里有"删除机器人"
                // 但对应调用链未能在 net/apis.dart 里定位到独立接口，这里先只
                // 停用并提示，不假装有一个真正的删除接口。
                await _stopOrResumeBot(true);
              }
            },
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : ListView(
                    children: <Widget>[
                      _buildHeader(),
                      const Divider(height: 1),
                      if (_isGroup) _buildGroupSection(),
                      if (_isP2P) _buildP2PSection(),
                      if (_isBot) _buildBotSection(),
                    ],
                  ),
      ),
    );
  }
}

/// 确认停用/删除好友的二次确认弹窗（对应反汇编 `ConfirmDeleteFriendDialog`）。
///
/// TODO(rebuild): 反汇编里这个弹窗标题是"确认停用"、正文是独立的 " ?" 字符串
/// 常量——很可能是拼接在某个前缀文案后面的问号（比如"确认删除好友 ?"），具体
/// 前缀文本反汇编里没能定位到，这里按"删除好友"场景重写了一句完整文案。
class ConfirmDeleteFriendDialog extends StatelessWidget {
  const ConfirmDeleteFriendDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('确认停用'),
      content: const Text('确认删除这位好友吗？'),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('确认停用'),
        ),
      ],
    );
  }
}
