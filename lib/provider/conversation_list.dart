// 本文件是基于 CONTRACT.md 第 6 节的约定 + proto 协议（conversation.pb.dart）+
// Dart AOT 反汇编痕迹（asm/myapp_mobile/provider/conversation_list.dart）重建的会话列表
// 状态管理层，不是对原 APK 的逐字节还原。
//
// 反汇编证据说明（和原始实现的已知出入，见文件末尾任务汇报）：
// `asm/myapp_mobile/provider/conversation_list.dart` 里能看到的 `ConversationListItem`
// (class id 534, size 0x44) 是彻底的空壳类，没有任何字段/方法体可供反推；文件里剩下的
// 全部字节码其实是 `ChangeNotifier` 自身的公共方法（`addListener` 等，跨文件共享/折叠），
// 并不是针对本文件业务逻辑的特化代码——换句话说，这份反汇编对"会话列表到底怎么管理状态"
// 这件事本身没有提供可用证据。本文件按 CONTRACT.md 第 6 节明确要求的架构
// （`StateNotifier<List<...>>` + `StateNotifierProvider`）实现，而不是反汇编里看到的
// `ChangeNotifier` 继承链，这是刻意的架构选择，不是推断错误，详见任务汇报里的说明。
//
// 2026-12-27 补充（chat-core 核对 conversation_detail.dart 的 message_receive 处理时
// 发现 `ConversationListNotifier.sortConversationList(...)` 这个方法名在本文件里缺失，
// 回去反查确认）：
// `sortConversationList` 并不是云湖 1.0.12+13 新增的方法——旧版本反汇编
// （fby/asm/.../conversation_list.dart 第 1680 行起）和新版本（out/asm/...，同样在
// 第 1680 行起）字节码完全一致，纯粹是之前重建时漏实现了这一个方法，不是版本差异。
// 方法体证据确凿且是纯本地操作、**不发网络请求**：参数是一个 Map（原始反汇编里从
// WebSocket 推送解出来的 `{userId: chatId, sort: 排序值字符串}`），逻辑是
// 1) 用 `userId`（这里语义是 chatId）去 `this.field_23`（对应我们的 `state`/
// `conversations` 存储）里查找已有会话项；2) 找到的话把 `sort` 字段
// `int.parse()` 后直接赋值覆盖；3) 不管有没有找到，都把 `field_23` 的全部 value
// 重新收集成列表、`.sort()` 一遍、存回 `field_27`（对外暴露的列表)，再
// `notifyListeners()`。本文件按这个证据加了 [sortConversationList]，签名改成更
// Dart 习惯的 `(String chatId, int sort)` 而不是原始的 Map 参数。
// 其它原始方法名（`reloadConversationList`/`getConversationSortList`/
// `showRedPointWithUserId`/`dismissRedPointAndAtWithUserId`/
// `getConversationListLength`/`updateConversationMap`）暂时还没有在本文件里对应
// 实现，目前的 `refresh()`/`searchConversationSortList()`/`dismissUnread()` 是按
// 功能对应而不是按原始方法名 1:1 对应的；如果其它模块的反汇编里也直接按名字调用了
// 这几个方法，请告诉我，我再补。

import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/conversation.pb.dart';
import 'package:myapp_mobile/proto/websocket.pb.dart';
import 'package:myapp_mobile/utils/websocket.dart' show WsCmd;

/// 会话列表里单条会话的 UI 包装。
///
/// proto 侧的 [ConversationListResponseConversationItem]（见
/// `lib/proto/conversation.pb.dart`，对应 full.proto 里会话列表接口的响应 item）
/// 字段已经很齐全（chatId/chatType/conversationName/conversationContent/sort/
/// unreadCount/avatarUrl/msgTime/...），没有必要再重新定义一遍重复字段。按
/// CONTRACT.md 第 6 节的建议，这里只做一层轻量包装：暴露 UI 常用的 getter，并提供
/// [copyWith] 方便在未读数/排序变化时产出一份新的不可变数据（[ConversationListNotifier]
/// 的 state 是 `List<ConversationItem>`，riverpod 期望每次变更都换一个新对象，不直接
/// 改 proto 消息的字段）。
class ConversationItem {
  ConversationItem(this.data);

  /// 原始会话数据，所有服务端字段都在这里面，UI 层这里没暴露的 getter 也可以直接取。
  final ConversationListResponseConversationItem data;

  String get chatId => data.chatId;
  ChatType get chatType => data.chatType;

  /// 会话展示名称：`chatName`（群名片/备注一类，具体语义反汇编未能确认）优先于
  /// `conversationName`，两者都没有时兜底使用 `conversationName`（空字符串）。
  String get name =>
      data.chatName.isNotEmpty ? data.chatName : data.conversationName;

  String get avatarUrl => data.avatarUrl;
  String get lastContent => data.conversationContent;
  int get unreadCount => data.unreadCount.toInt();
  int get sort => data.sort.toInt();
  int get msgTime => data.msgTime.toInt();
  bool get isAt => data.isAt.toInt() != 0;
  bool get noNotify => data.noNotify.toInt() != 0;

  /// 产出一份未读数/排序权重/最近一条内容被覆盖后的新副本，其余字段原样保留。
  ConversationItem copyWith({
    Int64? unreadCount,
    Int64? sort,
    Int64? msgTime,
    String? conversationContent,
    Int64? isAt,
  }) {
    final ConversationListResponseConversationItem cloned = data.clone()
        as ConversationListResponseConversationItem;
    if (unreadCount != null) cloned.unreadCount = unreadCount;
    if (sort != null) cloned.sort = sort;
    if (msgTime != null) cloned.msgTime = msgTime;
    if (conversationContent != null) {
      cloned.conversationContent = conversationContent;
    }
    if (isAt != null) cloned.isAt = isAt;
    return ConversationItem(cloned);
  }
}

/// 会话列表状态管理：拉取会话列表，并在收到 WebSocket 推送时更新未读数/重新排序。
///
/// 对应 CONTRACT.md 第 6 节要求的 `ConversationListNotifier extends
/// StateNotifier<List<...>>`。
class ConversationListNotifier extends StateNotifier<List<ConversationItem>> {
  ConversationListNotifier() : super(const <ConversationItem>[]) {
    // `Global.eventBus` 广播的 [WSMessage] 目前只会是 cmd 为 `push_message` 的帧
    // （见 `utils/websocket.dart::_handleRawMessage`，它只在这一个分支 fire 整个
    // WSMessage），所以理论上不用再按 cmd 过滤一次；这里仍然留一层 `cmd` 判断，
    // 是为了在 `WebsocketUtils` 未来扩展出别的 WSMessage 广播分支时不至于误处理。
    _pushSub = Global.eventBus.on<WSMessage>().listen(_onPushMessage);
    // `invite_apply` / `agree_invite_apply` 对会话列表排序/未读数的具体影响，
    // 反汇编里没有留下可用证据（见文件开头说明），这里按"群/好友关系变化，不如
    // 直接重新拉一次列表保险"的最小可用策略处理，并打 TODO 标注。
    _transSub = Global.eventBus.on<TransEvent>().listen(_onTransEvent);
    refresh();
  }

  StreamSubscription<WSMessage>? _pushSub;
  StreamSubscription<TransEvent>? _transSub;

  /// 当前正打开的会话，用于接收推送时不再累加未读。
  String? _activeChatId;

  bool loading = false;

  /// 拉取会话列表（`NetDio().getConvertionList()`）并按 `sort` 降序排列。
  ///
  /// TODO(rebuild): `sort` 具体的排序方向（数值越大越靠前还是越小越靠前）
  /// proto 注释和反汇编都没有说明，这里按"数值越大越靠前"的常见约定实现；如果
  /// 联调发现方向反了，只需要调换下面 compareTo 的两个参数。
  Future<void> refresh() async {
    loading = true;
    try {
      final ConversationListResponse resp =
          await NetDio.instance.getConvertionList();
      // `_run()`/`NetException` 只检查 HTTP 状态码，不检查 protobuf 里的业务状态码
      // `header.code`（其它几个页面，如 create_bot.dart/create_group.dart，都在
      // 调用点自己判断了这个字段）。这里之前漏掉了同样的判断：HTTP 200 + header.code
      // 非 CS_SUCCESS（比如 token 失效）时，`resp.conversations` 是空的，之前会被
      // 当成"正常请求、确实没有会话"直接覆盖 state，界面上看到的就是"没有任何会话"
      // 且没有任何报错提示——这正是用户反馈的现象，不是 accept header 的问题。
      if (resp.header.code != CodeStatus.CS_SUCCESS) {
        BotToast.showText(
          text: resp.header.message.isNotEmpty
              ? resp.header.message
              : '会话列表获取失败',
        );
        return;
      }
      final List<ConversationItem> items =
          resp.conversations.map(ConversationItem.new).toList()
            ..sort((a, b) => b.sort.compareTo(a.sort));
      for (final ConversationItem item in items) {
        Global.setAvatarUrl(item.chatId, item.avatarUrl);
      }
      state = _activeChatId == null
          ? items
          : items
              .map((ConversationItem item) => item.chatId == _activeChatId
                  ? item.copyWith(unreadCount: Int64(0), isAt: Int64(0))
                  : item)
              .toList();
    } finally {
      loading = false;
    }
  }

  /// 按关键字过滤当前会话列表，对应反汇编 `ConversationListNotifier::
  /// searchConversationSortList`（`home.dart` 的搜索框直接调用这个方法名，
  /// 不是另外一个独立的搜索结果页）。
  ///
  /// TODO(rebuild): 反汇编方法体本身是空壳，具体过滤规则（只匹配名称？还是
  /// 连最近消息内容也算？大小写是否敏感？）没能确认，这里按最通用的实现：
  /// 名称或最近一条消息内容，大小写不敏感包含匹配，结果维持 [state] 原有的
  /// 排序。
  List<ConversationItem> searchConversationSortList(String keyword) {
    if (keyword.isEmpty) return state;
    final String lower = keyword.toLowerCase();
    return state
        .where((ConversationItem item) =>
            item.name.toLowerCase().contains(lower) ||
            item.lastContent.toLowerCase().contains(lower))
        .toList();
  }

  /// 收到 WebSocket 推送消息：更新最近一条内容/时间并挪到最前。
  /// 自己发的消息、当前正在查看的会话不累加未读；@ 自己时标记 isAt。
  void _onPushMessage(WSMessage message) {
    if (message.header.cmd != WsCmd.pushMessage) {
      return;
    }
    PushMessage push;
    try {
      push = PushMessage.fromBuffer(message.data.value);
    } catch (_) {
      // TODO(rebuild): `data` 的 `Any.typeUrl` 理论上可能对应别的消息类型，
      // 反汇编里只看到 push_message 走 PushMessage 这一条路径，解不出来就忽略。
      return;
    }
    final int index = state.indexWhere((item) => item.chatId == push.chatId);
    if (index < 0) {
      if (push.chatId == _activeChatId) _dismissOnServer(push.chatId);
      refresh();
      return;
    }
    final ConversationItem old = state[index];
    Global.setAvatarUrl(
      push.sender.senderId,
      push.sender.senderAvatarUrl,
    );
    final bool self = push.sender.senderId == Global.userInfo.userId;
    final bool mentionSelf =
        push.content.at.contains(Global.userInfo.userId);
    final bool active = push.chatId == _activeChatId;
    final bool addUnread = !self && !active;
    final ConversationItem updated = old.copyWith(
      unreadCount:
          addUnread ? Int64(old.unreadCount + 1) : old.data.unreadCount,
      isAt: active ? Int64(0) : (mentionSelf ? Int64(1) : old.data.isAt),
      msgTime: push.sendTime,
      sort: Int64(push.sendTime.toInt()),
      conversationContent: push.content.text,
    );
    final List<ConversationItem> next = List<ConversationItem>.from(state)
      ..removeAt(index)
      ..insert(0, updated);
    state = next;
    if (active) {
      _dismissOnServer(push.chatId);
    }
  }

  /// TODO(rebuild): `invite_apply` / `agree_invite_apply` 两个事件具体会不会
  /// 改变某条会话的未读数/排序，反汇编是空壳调用（`TransEvent(cmd, '')` 没有
  /// 携带 chatId 之类的定位信息，见 `common/global.dart` 里 TransEvent 的注释），
  /// 没法定位到具体是哪条会话，这里最小可用地重新拉一次整个列表。
  void _onTransEvent(TransEvent event) {
    if (event.type == WsCmd.inviteApply || event.type == WsCmd.agreeInviteApply) {
      refresh();
    }
  }

  /// 清除某个会话的未读角标，并调用 `dismissNotificationApi()` 通知服务端已读。
  Future<void> dismissUnread(String chatId) async {
    final int index = state.indexWhere((item) => item.chatId == chatId);
    if (index >= 0 && (state[index].unreadCount > 0 || state[index].isAt)) {
      final List<ConversationItem> next = List<ConversationItem>.from(state);
      next[index] =
          next[index].copyWith(unreadCount: Int64(0), isAt: Int64(0));
      state = next;
    }
    await _dismissOnServer(chatId);
  }

  Future<void> _dismissOnServer(String chatId) async {
    try {
      await NetDio.instance.dismissNotificationApi(chatId: chatId);
    } catch (_) {
      // 接口失败不回滚，避免已看过的会话重新出现未读角标。
    }
  }

  /// 进入聊天页：记录当前会话并把它标记为已读。
  void enterChat(String chatId) {
    _activeChatId = chatId;
    dismissUnread(chatId);
  }

  /// 离开聊天页：只有仍停留在该会话时才清掉记录。
  void leaveChat(String chatId) {
    if (_activeChatId == chatId) _activeChatId = null;
  }

  /// 对应反汇编 `ConversationListNotifier::sortConversationList`：纯本地操作，
  /// **不发网络请求**。给定 chatId 和新的 sort 值，找到对应会话项、更新它的
  /// `sort` 字段，然后对整个列表重新排序并发布新的 state。
  ///
  /// 证据见文件开头补充说明：反汇编里即使没找到对应 chatId，也会照常把已有列表
  /// 重新 `.sort()` 一遍再 `notifyListeners()`，这里保留了同样的行为（找不到就
  /// 跳过赋值，但仍然重新排序一次已有列表）。
  void sortConversationList(String chatId, int sort) {
    final List<ConversationItem> current = List<ConversationItem>.from(state);
    final int index = current.indexWhere((item) => item.chatId == chatId);
    if (index >= 0) {
      current[index] = current[index].copyWith(sort: Int64(sort));
    }
    current.sort((a, b) => b.sort.compareTo(a.sort));
    state = current;
  }

  @override
  void dispose() {
    _pushSub?.cancel();
    _transSub?.cancel();
    super.dispose();
  }
}

/// 对应 CONTRACT.md 第 6 节要求的 provider 入口，页面层通过
/// `ref.watch(conversationListProvider)` 拿到当前会话列表。
final StateNotifierProvider<ConversationListNotifier, List<ConversationItem>>
    conversationListProvider =
    StateNotifierProvider<ConversationListNotifier, List<ConversationItem>>(
  (ref) => ConversationListNotifier(),
);
