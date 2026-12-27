// 本文件是基于 CONTRACT.md 第 6 节的约定 + proto 协议（message.pb.dart /
// websocket.pb.dart）+ Dart AOT 反汇编痕迹
// （asm/myapp_mobile/provider/message_list_notifier.dart）重建的消息列表状态管理层，
// 不是对原 APK 的逐字节还原。
//
// 反汇编证据说明（供其它模块核对，也写进了任务汇报里）：
// 1. 原始 `MessageListNotifier` 的方法名能确认的有：`getMessageByChatId`
//    （首次拉历史）、`getMessagePreviousPage`（翻历史消息）、`sendNewTextMessage`
//    （发文本，`async`）、`sendNewFormMessage`、`sendNewImageMessage`，以及它们
//    内部都会在结束时调用 `notifyListeners()`，说明原始实现是 `ChangeNotifier` 风格
//    （不是 riverpod `StateNotifier`，见下面第 3 点的架构取舍说明）。
// 2. 反汇编里能明确看到一个内部字段（构造函数里 `LoadField r->field_23`，每个方法
//    都先 `containsKey(chatId)`，再 `_getValueOrData`/`[]=`）是一个
//    **`Map<String, List<MessageItem>> 按 chatId 分桶的缓存`**——这与
//    CONTRACT.md 要求的"支持按 chatId 维度管理当前会话消息列表"完全一致，本文件
//    按这个真实证据实现了 `_byChatId` 缓存，而不是凭空设计。
// 3. 反汇编里 `MessageListNotifier` 实际是直接继承 `ConversationListNotifier`
//    （一个独立的 `ChangeNotifier` 基类，和 CONTRACT.md 第 6 节描述的
//    riverpod `ConversationListNotifier` 完全是两个概念，只是恰好同名），而不是
//    riverpod 的 `StateNotifier<List<MessageItem>>`。CONTRACT.md 第 6 节和委托
//    任务都明确要求本文件用 `StateNotifier<List<MessageItem>>` + 配套 Provider，
//    这是为了和其它模块（页面层用 `ref.watch`）对接一致，所以这里按 CONTRACT 的
//    要求实现，**没有**照搬反汇编的 ChangeNotifier 继承链，这是刻意的架构选择。
// 4. 构造函数里确认了 `Global.eventBus.on<WSMessage>().listen(...)`，说明收到推送
//    消息后确实是通过事件总线插入消息列表的，这部分按证据实现。
// 5. `sendNewTextMessage`/`sendNewFormMessage` 内部都调用了
//    `NetDio().sendMessage()`，`getMessageByChatId`/`getMessagePreviousPage`
//    都调用了 `NetDio().getMsgList()`，方法名和 CONTRACT.md 第 5 节一致。

import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/models/message.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/common/common.pb.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/message.pb.dart';
import 'package:myapp_mobile/proto/websocket.pb.dart';
import 'package:myapp_mobile/utils/websocket.dart' show WsCmd;

/// 当前会话消息列表状态管理。
///
/// state（`List<MessageItem>`）始终是"当前正在查看的会话"的消息列表；内部另外维护
/// 一份 `Map<chatId, List<MessageItem>>` 缓存（[_byChatId]，对应反汇编里确认存在的
/// 按 chatId 分桶缓存，见文件开头第 2 点），这样切换会话、或者在别的会话收到推送时，
/// 不需要每次都重新从服务端拉历史。
class MessageListNotifier extends StateNotifier<List<MessageItem>> {
  MessageListNotifier() : super(const <MessageItem>[]) {
    // 同 conversation_list.dart 里的说明：这里收到的 WSMessage 目前只会是
    // push_message 帧，仍然留一层 cmd 判断是为了防御未来的扩展分支。
    _pushSub = Global.eventBus.on<WSMessage>().listen(_onPushMessage);
  }

  StreamSubscription<WSMessage>? _pushSub;

  /// 按 chatId 分桶的消息缓存（对应反汇编证据，见文件开头第 2 点）。
  final Map<String, List<MessageItem>> _byChatId = <String, List<MessageItem>>{};

  String? _currentChatId;
  ChatType _currentChatType = ChatType.CT_UNKNOWN;

  bool loading = false;
  bool hasMore = true;

  String? get currentChatId => _currentChatId;
  ChatType get currentChatType => _currentChatType;

  /// 切换到某个会话：如果缓存里已经有消息，先同步展示缓存内容，再异步刷新；
  /// 否则直接走首次拉取历史。
  ///
  /// 对应反汇编里的 `getMessageByChatId`（首次进入某个会话拉历史）。
  Future<void> openChat(String chatId, ChatType chatType) async {
    _currentChatId = chatId;
    _currentChatType = chatType;
    hasMore = true;
    final List<MessageItem>? cached = _byChatId[chatId];
    if (cached != null) {
      state = List<MessageItem>.unmodifiable(cached);
    } else {
      state = const <MessageItem>[];
    }
    await loadHistory(chatId: chatId, chatType: chatType);
  }

  /// 拉取某个会话最新的一页消息（`previousMsgId` 为空，对应 proto
  /// `MsgListRequest.previous_msg_id` 默认值），对应反汇编 `getMessageByChatId`。
  Future<void> loadHistory({String? chatId, ChatType? chatType}) async {
    final String targetChatId = chatId ?? _currentChatId ?? '';
    final ChatType targetChatType = chatType ?? _currentChatType;
    if (targetChatId.isEmpty) return;
    loading = true;
    try {
      final MsgListResponse resp = await NetDio.instance.getMsgList(
        chatId: targetChatId,
        chatType: targetChatType,
      );
      final List<MessageItem> items = resp.msgs
          .map((item) => MessageItem.fromProto(
                item,
                chatId: targetChatId,
                chatType: targetChatType,
              ))
          .toList();
      // 历史接口按"从新到旧"返回还是"从旧到新"返回，proto 注释/反汇编都没有明确
      // 说明；这里假设和大多数 IM 一样是"从新到旧"，为了让 UI 按时间正序展示，
      // 反转一下顺序。
      // TODO(rebuild): 如果联调发现顺序反了，去掉下面这行 reversed 即可。
      final List<MessageItem> ordered = items.reversed.toList();
      _byChatId[targetChatId] = ordered;
      hasMore = items.isNotEmpty;
      if (targetChatId == _currentChatId) {
        state = List<MessageItem>.unmodifiable(ordered);
      }
    } finally {
      loading = false;
    }
  }

  /// 翻更早的历史消息，对应反汇编 `getMessagePreviousPage`：用当前已知最早一条
  /// 消息的 `msgId` 作为 `previousMsgId` 请求上一页，拉到的结果拼接在前面。
  Future<void> loadMoreHistory() async {
    final String? chatId = _currentChatId;
    if (chatId == null || !hasMore || loading) return;
    final List<MessageItem> existing = _byChatId[chatId] ?? const <MessageItem>[];
    if (existing.isEmpty) {
      await loadHistory();
      return;
    }
    loading = true;
    try {
      final MsgListResponse resp = await NetDio.instance.getMsgList(
        chatId: chatId,
        chatType: _currentChatType,
        previousMsgId: existing.first.msgId,
      );
      if (resp.msgs.isEmpty) {
        hasMore = false;
        return;
      }
      final List<MessageItem> older = resp.msgs
          .map((item) => MessageItem.fromProto(
                item,
                chatId: chatId,
                chatType: _currentChatType,
              ))
          .toList()
          .reversed
          .toList();
      final List<MessageItem> merged = <MessageItem>[...older, ...existing];
      _byChatId[chatId] = merged;
      if (chatId == _currentChatId) {
        state = List<MessageItem>.unmodifiable(merged);
      }
    } finally {
      loading = false;
    }
  }

  /// 发送一条文本消息，对应反汇编 `sendNewTextMessage`（原方法是 `async`，内部
  /// 调用 `NetDio().sendMessage()`，结束前 `notifyListeners()`）。
  ///
  /// 本地先插入一条 [MessageSendStatus.sending] 状态的乐观消息，服务端返回成功后
  /// 把状态改成 [MessageSendStatus.success] 并补上服务端下发的 `sequence`；请求
  /// 失败则改成 [MessageSendStatus.failed]。
  Future<void> sendText(String text) async {
    final String? chatId = _currentChatId;
    if (chatId == null || text.isEmpty) return;
    final ChatType chatType = _currentChatType;
    final Content content = Content()..text = text;
    final MessageItem optimistic = MessageItem.optimistic(
      senderId: Global.userInfo.userId,
      senderNickname: Global.userInfo.nickname,
      senderAvatarUrl: Global.userInfo.avatarUrl,
      chatId: chatId,
      chatType: chatType,
      contentType: ContentType.CONTENT_TYPE_TEXT,
      content: content,
    );
    _appendLocal(chatId, optimistic);

    final MsgSendRequest request = MsgSendRequest()
      ..chatId = chatId
      ..chatType = chatType
      ..content = content
      ..contentType = ContentType.CONTENT_TYPE_TEXT;
    try {
      final MsgSendResponse resp = await NetDio.instance.sendMessage(request);
      _updateLocalStatus(
        chatId,
        optimistic,
        MessageSendStatus.success,
        sequence: resp.sequence,
      );
    } catch (_) {
      _updateLocalStatus(chatId, optimistic, MessageSendStatus.failed);
    }
  }

  /// 把一条已经构造好的 [MessageItem] 追加到当前状态（成功发送后由服务端回执/推送
  /// 驱动插入的通用入口，也可以给 `sendNewFormMessage`/`sendNewImageMessage` 这类
  /// 还没来得及做成独立方法的消息类型复用）。
  void _appendLocal(String chatId, MessageItem item) {
    final List<MessageItem> existing = List<MessageItem>.from(
      _byChatId[chatId] ?? const <MessageItem>[],
    )..add(item);
    _byChatId[chatId] = existing;
    if (chatId == _currentChatId) {
      state = List<MessageItem>.unmodifiable(existing);
    }
  }

  /// 因为 [MessageItem.sendStatus] 不是 `final`（本来就只在本地乐观消息上才会变化，
  /// 见 `models/message.dart` 的注释），这里直接改字段再触发一次状态刷新来通知
  /// riverpod 监听者，不需要重新构造整个 MessageItem。
  void _updateLocalStatus(
    String chatId,
    MessageItem item,
    MessageSendStatus status, {
    Int64? sequence,
  }) {
    item.sendStatus = status;
    // TODO(rebuild): 服务端返回的 `sequence` 具体要不要回填进这条本地消息、
    // 以后撤回/编辑消息要不要靠它定位，反汇编没能确认，这里只是把值取出来但暂时
    // 不强行塞回 [MessageItem]（它目前的 `sequence` 字段是 `final`）。
    final List<MessageItem>? bucket = _byChatId[chatId];
    if (bucket != null && bucket.contains(item) && chatId == _currentChatId) {
      state = List<MessageItem>.unmodifiable(bucket);
    }
  }

  /// 收到 WebSocket 推送消息：解析出 [PushMessage]，按 `chatId` 插入对应会话的
  /// 缓存；如果正好是当前打开的会话，同步刷新 state。
  void _onPushMessage(WSMessage message) {
    if (message.header.cmd != WsCmd.pushMessage) {
      return;
    }
    PushMessage push;
    try {
      push = PushMessage.fromBuffer(message.data.value);
    } catch (_) {
      // TODO(rebuild): 同 conversation_list.dart 里的说明，`Any` 解不出来就忽略。
      return;
    }
    final MessageItem item = MessageItem(
      msgId: push.msgId,
      senderId: push.sender.senderId,
      senderNickname: push.sender.senderNickname,
      senderAvatarUrl: push.sender.senderAvatarUrl,
      chatId: push.chatId,
      chatType: push.chatType,
      contentType: push.contentType,
      content: push.content,
      sendTime: push.sendTime.toInt(),
      sequence: push.sequence.toInt(),
      isRecall: push.isRecall.toInt() != 0,
      parentId: push.parentId,
    );
    _appendLocal(push.chatId, item);
  }

  @override
  void dispose() {
    _pushSub?.cancel();
    super.dispose();
  }
}

/// 对应 CONTRACT.md 第 6 节要求的 provider 入口。
final StateNotifierProvider<MessageListNotifier, List<MessageItem>>
    messageListProvider =
    StateNotifierProvider<MessageListNotifier, List<MessageItem>>(
  (ref) => MessageListNotifier(),
);
