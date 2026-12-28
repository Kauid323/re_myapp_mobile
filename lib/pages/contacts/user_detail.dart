// lib/pages/contacts/user_detail.dart
//
// === 反汇编证据 vs 推断 ===
//
// 反汇编文件 `asm/myapp_mobile/pages/contacts/user_detail.dart` 里编译后的真实类名是
// `UserDetailPage`（文件开头 `class UserDetailPage extends StatefulWidget`，
// `class _UserDetailPageState extends State<UserDetailPage>`），和任务描述给的名字一致。
//
// 能从反汇编里确认的信息：
// - `createState()` 里会先分配一个 `User1()`（`lib/proto/group.pb.dart` 里字段集和顶层
//   `User` 基本一致的轻量 user 消息：userId/nickname/nicknameId/avatarUrl/avatarId/isVip）
//   存进 state 的字段，说明页面一打开（数据还没拉回来之前）就用一个空的 `User1` 占位展示，
//   这里按这个证据还原出"先用导航参数拼一个 User1 占位，再异步拉详情覆盖"的行为。
// - 图片资源：`images/contacts/contacts_bg.png`（背景图）、
//   `images/contacts/contacts_btn.png`（加好友按钮背景）、
//   `images/contacts/contacts_chat.png`（发消息按钮图标）——二进制图片本身按
//   CONTRACT.md 第 0 节第 3 条不处理，这里用纯色背景 + Material 图标代替。
// - 头像网络请求带了 `Referer: http://myapp.jwznb.com` 请求头，属于图片加载细节，这里不
//   接入（不影响编译/基本可用性），用 TODO 标注。
// - `NetDio.applyFriendApi(userId, [message])`：点击"加好友"按钮调用，成功后反汇编里能看到
//   "申请成功" 字符串常量（配合 "code"/"msg" 两个字段名，说明是从接口返回体里取状态码和
//   提示文案），这里用 SnackBar 复现成功提示。
// - 有一次 `Navigator.push`，上下文在"发消息"按钮（`contacts_chat.png`）附近，目标应该是
//   聊天会话页；不在本任务范围内（由负责 `lib/pages/home/message_list/` 的子任务实现），
//   这里先用提示占位。
//
// TODO(rebuild): 反汇编没能在本文件里直接确认调用 `getUserInfoById`/`getUserInfoApi`
// （只确认了 `applyFriendApi`），但页面明显需要展示比导航参数更完整的资料（比如上线天数、
// VIP 状态等 `User2` 才有的字段），这里按"页面打开后用 userId 主动刷新一次详情"的常见做法
// 调用 `NetDio.getUserInfoById`，如果以后发现反汇编证据不支持这次调用，需要去掉。

import 'package:flutter/material.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/home/conversation_detail.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/group.pb.dart';
import 'package:myapp_mobile/proto/user.pb.dart';

/// 用户资料详情页：展示用户基本信息，支持发起加好友申请。
class UserDetailPage extends StatefulWidget {
  const UserDetailPage({
    super.key,
    required this.userId,
    this.initialNickname,
    this.initialAvatarUrl,
  });

  final String userId;

  /// 从上一页（通讯录列表）带过来的昵称/头像，用于详情还没拉回来之前先行展示。
  final String? initialNickname;
  final String? initialAvatarUrl;

  @override
  State<UserDetailPage> createState() => _UserDetailPageState();
}

class _UserDetailPageState extends State<UserDetailPage> {
  // 对应反汇编 `createState()` 里确认的"先用空 User1 占位"证据。
  late User1 _user = User1()
    ..userId = widget.userId
    ..nickname = widget.initialNickname ?? ''
    ..avatarUrl = widget.initialAvatarUrl ?? '';

  bool _loading = true;
  bool _applying = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final UserGetResponse resp =
          await NetDio.instance.getUserInfoById(userId: widget.userId);
      final User2 user2 = resp.user;
      if (!mounted) return;
      setState(() {
        _user = User1()
          ..userId = user2.userId
          ..nickname = user2.nickname
          ..nicknameId = user2.nicknameId
          ..avatarUrl = user2.avatarUrl
          ..avatarId = user2.avatarId
          ..isVip = user2.isVip;
      });
      Global.setAvatarUrl(user2.userId, user2.avatarUrl);
    } on NetException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _applyFriend() async {
    if (_applying) return;
    setState(() => _applying = true);
    try {
      // applyFriendApi 真实参数是 chatId + chatType（同一个接口承担加好友/
      // 加群两种申请，见 friend_add_page.dart 的用法），不是 userId——这里
      // 是用户详情页发起加好友，chatType 固定传 CT_P2P。
      await NetDio.instance.applyFriendApi(
        chatId: widget.userId,
        chatType: ChatType.CT_P2P,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('申请成功')));
    } on NetException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  void _openChat() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConversationDetailPage(
          chatId: widget.userId,
          chatType: ChatType.CT_P2P.value,
          title: _user.nickname,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverAppBar(
              pinned: true,
              expandedHeight: 220,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    // images/contacts/contacts_bg.png 背景图，二进制资源不处理，这里用
                    // 主题色纯色背景代替骨架。
                    Container(
                      color: Theme.of(context).colorScheme.primaryContainer,
                    ),
                    Center(
                      child: ChatWidgets.buildAvatarWithSizeWidget(
                        _user.avatarUrl,
                        84,
                        id: _user.userId,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            _user.nickname.isNotEmpty
                                ? _user.nickname
                                : _user.userId,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_user.isVip.toInt() != 0) ...<Widget>[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified,
                            color: Colors.amber,
                            size: 18,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID：${_user.userId}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    if (_loading) ...<Widget>[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(),
                    ],
                    if (_error != null) ...<Widget>[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _openChat,
                            icon: const Icon(Icons.chat_bubble_outline),
                            label: const Text('发消息'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _applying ? null : _applyFriend,
                            icon: const Icon(Icons.person_add_alt),
                            label: Text(_applying ? '申请中...' : '加好友'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
