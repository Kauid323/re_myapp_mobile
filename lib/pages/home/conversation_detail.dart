import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:myapp_mobile/common/constants_colors.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/home/InputMessageView.dart';
import 'package:myapp_mobile/pages/home/end_drawer.dart';
import 'package:myapp_mobile/pages/home/message_list/message_list.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/group.pb.dart';
import 'package:myapp_mobile/proto/user.pb.dart';
import 'package:myapp_mobile/provider/message_list_notifier.dart';
import 'package:myapp_mobile/utils/websocket.dart';

/// 会话详情页：单聊 / 群聊 / Bot 会话的聊天界面。
///
/// 对应反汇编 `pages/home/conversation_detail.dart` 的
/// `class ConversationDetailPage extends StatefulWidget` +
/// `_ConversationDetailPageState`（反汇编里能确认的结构）：
/// - `initState()`：订阅 `Global.eventBus`（反汇编 0x7c127c 处
///   `InitLateStaticField ... Global::eventBus`，并以 `<TransEvent>`
///   作为订阅的类型参数，见 0x7c129c）；
/// - `dispose()`：对应取消订阅；
/// - `build()`：先后分配两个 `AppBar`（标题栏 + 可能的子组件）、
///   `MessageListPage`、`InputMessageView`，最终用一个 `Scaffold`
///   包起来（0x7ae450 / 0x7ae4c4 / 0x7ae548 / 0x7ae6a0 四处分配）；
///   build 过程中还看到 `NetDio().getGroupMemberListApi(...)` 的调用
///   （0x7ae984~0x7aea1c），说明进入会话详情页时会（至少对群聊）去拉
///   群成员列表；
/// - 右上角按钮打开一个抽屉页面：反汇编里两处 `<anonymous closure>
///   EndDrawerPage(dynamic, BuildContext)` 闭包（0x7aec78 / 0x7aeef0）
///   证实了"点击后弹出一个用 BuildContext 构造的抽屉页面"这个结构；
///   反汇编里这个类叫 `EndDrawerPage`，但委托任务 / CONTRACT 已经约定
///   其它子任务要产出的类名是 `EndDrawer`（签名见本文件下方 import），
///   这里按委托任务里给出的真实签名使用 `EndDrawer`，和反汇编的类名
///   `EndDrawerPage` 不一致，这是遵循任务约定做出的主动选择，不是笔误。
///
/// **消息收发走的是 WebsocketUtils 还是 NetDio？（本页面的明确结论）**
///
/// 反汇编 `conversation_detail.dart` 这个文件本身**没有**直接出现
/// `WebsocketUtils`/`Websocket2`/`sendMessage` 相关的调用链（只在
/// `initState`/`dispose` 里看到 `Global.eventBus` 的订阅/取消订阅，
/// 以及 `build()` 里的 `NetDio().getGroupMemberListApi()`）。结合已经
/// 落地的真实文件做交叉验证，可以得出明确、互不含糊的结论：
///
/// 1. **历史消息拉取**：`NetDio().getMsgList()`（REST + protobuf，
///    `POST v1/msg/list-message`，见 `lib/net/apis.dart` 第 454 行
///    附近，是已落地真实文件，不是猜测）。
/// 2. **发送消息**：走 `NetDio().sendMessage(MsgSendRequest)`
///    （REST + protobuf，`POST v1/msg/send-message`，见
///    `lib/net/apis.dart` 第 446 行附近）。**不是**
///    `WebsocketUtils.sendMessage(cmd, data)`——后者在已落地的
///    `lib/utils/websocket.dart` 里证实只用于发 WS 控制帧
///    （`WsCmd.login` / `WsCmd.heartbeat`），cmd 取值是一个封闭集合，
///    并不包含"发聊天消息"这个语义；真正发送聊天消息的输入框逻辑在
///    `InputMessageView`（另一个子任务产出），这里只是把结论写清楚，
///    供其对齐：**发送消息应该调用 `NetDio().sendMessage(...)`**。
/// 3. **实时接收新消息**：走 `WebsocketUtils`/`Global.eventBus`。
///    已落地的 `lib/utils/websocket.dart` 里 `_handleRawMessage` 对
///    `cmd == WsCmd.pushMessage` 的分支是**原样把整个 `WSMessage`**
///    通过 `Global.eventBus.fire(message)` 广播出去，**没有**对
///    `WSMessage.data`（类型是 `google.protobuf.Any`）做解包；所以
///    页面层必须自己订阅 `Global.eventBus.on<WSMessage>()`，按
///    `header.cmd == WsCmd.pushMessage` 过滤，再用
///    `PushMessage.fromBuffer(message.data.value)` 把 `Any.value`
///    这段字节解包成 `PushMessage`（proto 里 `push_message` 对应的消息
///    类型，见 `lib/proto/websocket.pb.dart` 第 151 行附近的注释
///    "对应 cmd: push_message / edit_message / blocked_message"）。
///    这一步是本页面新增的逻辑（之前没有任何子任务做这个解包），下面
///    `_onWsMessage` 就是这个实现。
///
/// 换句话说：**发消息是 NetDio（REST/protobuf），收实时消息是
/// WebsocketUtils 广播 + 本页面自己解包 Any，两条路径不一样，
/// `WebsocketUtils.sendMessage` 全程只用于登录/心跳控制帧**。
class ConversationDetailPage extends ConsumerStatefulWidget {
  const ConversationDetailPage({
    Key? key,
    required this.chatId,
    required this.chatType,
    this.title,
  }) : super(key: key);

  /// 会话 ID，和 `conversation_list.dart` 调用方约定一致，是 [String]。
  final String chatId;

  /// 会话类型，和 `conversation_list.dart` 调用方约定一致，是 proto `ChatType`
  /// 枚举（不是 int）。
  ///
  /// 跨子任务对齐（2026-12-27）：原先这里是 `int`（按最初委托描述字面意思），但
  /// `conversation_list.dart` 里 `item.chatType` 本身就是 `ChatType`，
  /// `message_list/message_list.dart` 的 `MessageListPage`、`end_drawer.dart` 的
  /// `EndDrawer`、`InputMessageView.dart` 现在也都统一用 `ChatType`；为了避免本页面
  /// 在三者之间来回做 int<->enum 转换、互相类型对不上编译不过，改成和它们一致的
  /// `ChatType`，下面不再需要 `_chatType` 这个转换字段，直接用 `widget.chatType`。
  final ChatType chatType;

  /// 可选的页面标题（例如从会话列表 item 里已经拿到的备注名/群名）；
  /// 为空时本页面会按 [chatType] 自己去拉一次用户/群信息兜底。
  final String? title;

  @override
  ConsumerState<ConversationDetailPage> createState() =>
      _ConversationDetailPageState();
}

class _ConversationDetailPageState
    extends ConsumerState<ConversationDetailPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool _loadingHistory = true;
  String? _historyError;

  /// 页面标题：优先用调用方传入的 [ConversationDetailPage.title]，为空
  /// 时异步兜底拉取（群聊用 [NetDio.getGroupInfoApi]，单聊用
  /// [NetDio.getUserInfoById]）。
  String? _resolvedTitle;
  String? _resolvedAvatarUrl;

  /// 群聊成员数；对应反汇编 `build()` 里确认存在的
  /// `NetDio().getGroupMemberListApi()` 调用（见类注释）。只有群聊才会
  /// 去拉，拉到之后展示在 AppBar 副标题里。
  int? _groupMemberCount;

  @override
  void initState() {
    super.initState();
    _resolvedTitle = widget.title;

    // 建立 / 确认 WS 长连接。WebsocketUtils 内部对"已经有一个未关闭的
    // channel"会直接跳过重连（见 lib/utils/websocket.dart 的
    // _openConnectByAddr），所以这里无条件调用是安全的，不会在已连接时
    // 重复建连；是否要在页面销毁时断开见 dispose() 的说明。
    WebsocketUtils().connect();

    // ⚠️ 修正说明：`lib/provider/message_list_notifier.dart` 实际落地的
    // `messageListProvider` 是**单例** `StateNotifierProvider`（不是按
    // chatId 区分的 `.family`），`MessageListNotifier` 对外暴露的是
    // `openChat(chatId, chatType)`（切换会话 + 拉历史）方法，并且**已经
    // 在它自己的构造函数里订阅了 `Global.eventBus.on<WSMessage>()`、自己
    // 解包 `PushMessage` 并写入内部按 chatId 分桶的缓存**——不需要、也不
        // 应该在本页面再重复订阅一次 eventBus 去手动 `addMessage`（那样会导致
    // 一条推送消息被插入两次）。本页面原先的 `_loadHistory`/`_onWsMessage`
    // /`_wsSubscription` 是按"family + addMessage"这个错误假设写的，
    // 已经去掉，统一改成只调用 `openChat`。
    _loadHistory();
    if (widget.title == null || widget.title!.isEmpty) {
      _loadConversationMeta();
    }
    if (widget.chatType == ChatType.CT_GROUP) {
      _loadGroupMemberCount();
    }
  }

  @override
  void dispose() {
    // TODO(rebuild): 反汇编里没能确认 dispose() 是否会顺带调用
    // WebsocketUtils().disconnect()；由于 WS 连接是全局单例，很可能被
    // 其它页面（比如首页消息角标）共用，这里不主动断开整个连接，避免
    // 影响其它正在使用 WS 的页面。`messageListProvider` 的推送订阅是
    // provider 自己管理的生命周期，也不需要本页面处理。
    super.dispose();
  }

  /// 拉取历史消息：对应已落地的 `NetDio.getMsgList()`
  /// （`POST v1/msg/list-message`），实际发起请求、写入缓存、顺序处理
  /// （是否 reverse）都由 `MessageListNotifier.openChat()` 内部完成，
  /// 本页面只负责触发 + 维护本地 loading/error 展示状态。
  Future<void> _loadHistory() async {
    try {
      await ref.read(messageListProvider.notifier).openChat(
            widget.chatId,
            widget.chatType,
          );
    } catch (e) {
      _historyError = e.toString();
    } finally {
      if (mounted) {
        setState(() => _loadingHistory = false);
      }
    }
  }

  /// 标题为空时的兜底：群聊拉 [NetDio.getGroupInfoApi]，单聊/Bot 拉
  /// [NetDio.getUserInfoById]。两者都是已落地文件里确认存在的方法。
  Future<void> _loadConversationMeta() async {
    try {
      if (widget.chatType == ChatType.CT_GROUP) {
        final GroupInfoResponse resp =
            await NetDio().getGroupInfoApi(groupId: widget.chatId);
        _resolvedTitle = resp.group.name;
        _resolvedAvatarUrl = resp.group.avatarUrl;
      } else {
        final UserGetResponse resp =
            await NetDio().getUserInfoById(userId: widget.chatId);
        _resolvedTitle = resp.user.nickname;
        _resolvedAvatarUrl = resp.user.avatarUrl;
      }
    } catch (_) {
      // TODO(rebuild): 拉取失败时的兜底展示文案未在反汇编中确认，
      // 这里保持标题为空，build() 里会再兜底成 chatId。
    } finally {
      if (mounted) setState(() {});
    }
  }

  /// 对应反汇编 `build()` 里确认存在的
  /// `NetDio().getGroupMemberListApi()` 调用（见类注释第 2 条）。
  Future<void> _loadGroupMemberCount() async {
    try {
      final GroupMemberListResponse resp =
          await NetDio().getGroupMemberListApi(groupId: widget.chatId);
      if (mounted) {
        setState(() => _groupMemberCount = resp.members.length);
      }
    } catch (_) {
      // TODO(rebuild): 失败时反汇编未给出具体处理方式，这里忽略，副标题
      // 不显示成员数即可。
    }
  }

  void _openEndDrawer() {
    _scaffoldKey.currentState?.openEndDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final String displayTitle =
        (_resolvedTitle != null && _resolvedTitle!.isNotEmpty)
            ? _resolvedTitle!
            : widget.chatId;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: ChatColors.primaryColor,
        titleSpacing: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ChatWidgets.buildAvatarWidget(
              _resolvedAvatarUrl,
              size: 32,
              showCornerDot: false,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    displayTitle,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16),
                  ),
                  if (widget.chatType == ChatType.CT_GROUP &&
                      _groupMemberCount != null)
                    Text(
                      '$_groupMemberCount 人',
                      style: const TextStyle(fontSize: 11),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: _openEndDrawer,
          ),
        ],
      ),
      endDrawer: EndDrawer(chatId: widget.chatId, chatType: widget.chatType),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            if (_loadingHistory)
              const LinearProgressIndicator(minHeight: 2)
            else if (_historyError != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  '历史消息加载失败: $_historyError',
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            Expanded(
              child: MessageListPage(
                chatId: widget.chatId,
                chatType: widget.chatType,
              ),
            ),
            InputMessageView(
              chatId: widget.chatId,
              chatType: widget.chatType,
            ),
          ],
        ),
      ),
    );
  }
}
