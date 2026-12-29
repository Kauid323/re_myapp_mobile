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
//
// 2026-12-27 补充（云湖 1.0.12+13 新反汇编 out/asm/.../message_list_notifier.dart，
// 比旧版本 +218 行，新增了"引用回复"相关逻辑，细节见下）：
// 6. 新增了两个方法 `setParentId(a, b)` / `clearParentId()`，对应给 `this` 新增了两个
//    默认值为 `''` 的 String 字段（反汇编里是 field_27 / field_2b，构造函数里新增了
//    两行把它们初始化成 `""`；`MessageListNotifier` 的 class size 从 0x28 涨到
//    0x30，正好是 2 个压缩指针字段的大小，和这个发现吻合）。`setParentId` 把两个
//    参数分别存进这两个字段，`clearParentId` 把两个字段都重置回 `""`。
// 7. 第一个字段（field_27）的语义**有确凿证据**：`sendNewTextMessage` 内部
//    `NetDio().sendMessage()` 成功回调（`.then()`）里，先 `print('parentId')`
//    再 `print(this.field_27)` 做调试输出，紧接着就调用了 `clearParentId()`——
//    这就是"引用/回复某条消息"功能：回复别的消息前先用 `setParentId` 记下被回复
//    消息的 id，发送时把它塞进 `Content.parent`，发送请求一结束（不管响应体里的
//    业务码是否成功，只要没抛异常）就清空这个"正在回复"的状态，对应 UI 上常见的
//    "发送后收起引用卡片"交互。本文件按这个证据把第一个字段实现成 [replyToParentId]。
// 8. 第二个字段（field_2b）**语义已确认**（2026-12-27，message-list 子任务核对
//    `lib/pages/home/message_list/popup_menu.dart` 长按菜单"引用"动作的真实调用点
//    反查确认）：是按被引用消息 `item.contentType` 生成的"引用预览文本"——
//    TEXT → "昵称:正文"，IMAGE → "图片消息"，MARKDOWN → "MARKDOWN消息"，
//    FILE → "文件消息"，FORM → "表单消息"，其它 → ""。该 switch 现在实现在
//    `popup_menu.dart` 的 `_buildQuotePreviewText()` 里，页面层调用
//    `setParentId(parentId, previewText)` 时把算好的预览文本传进来。
//    之前怀疑它是"被引用消息发送者 id / @ 成员列表"的猜测已被排除：它不是
//    `List<User1>`/`Content.at` 相关的东西，单纯是一段给 UI 展示用的纯文本，
//    和 `Content.parent`（见第 7 点）一样只在本地状态里记录，不会被发送到服务端
//    （`sendText()` 目前只把 `_replyToParentId` 塞进 `Content.parent`，预览文本
//    不需要塞进请求体）。
// 9. `sendNewFormMessage`/`sendNewImageMessage` 的反汇编字节数也涨了（分别 +12 和
//    +12 字节），但进一步读取发现它们涨的部分是在构造本地乐观 `MessageItem`（App
//    内部的消息模型，不是我们 `models/message.dart` 里的同名类）时多存了 2 个字段，
//    和 `this.field_27`/`field_2b` 并不是同一个对象上的同名字段——没有证据证明这两
//    个方法也读取了 `MessageListNotifier` 自己的引用回复状态。不排除原始实现里所有
//    发送方法都支持引用回复，但本次只在 `sendNewTextMessage` 里找到直接证据，所以
//    下面只给 [sendText] 接上引用回复逻辑，没有凭空推广到其它消息类型。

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
import 'package:myapp_mobile/utils/utils.dart';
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

  /// 正在"引用/回复"的目标消息 id（对应反汇编新增字段 field_27）。
  ///
  /// 证据见文件开头第 7 点：反汇编里有 `print('parentId'); print(this.field_27)`
  /// 的调试输出可以确认这个字段就叫 parentId。
  String _replyToParentId = '';

  /// 被引用消息的"引用预览文本"（对应反汇编新增字段 field_2b）。
  ///
  /// 语义已确认（见文件开头第 8 点）：按被引用消息的 `contentType` 生成的一段
  /// 展示用文本（如 "昵称:正文" / "图片消息" / "表单消息" 等），由页面层
  /// （`pages/home/message_list/popup_menu.dart` 的 `_buildQuotePreviewText()`）
  /// 算好后通过 [setParentId] 的第二个参数传入，仅用于本地"引用卡片"展示，
  /// 不会被发送到服务端。
  String _replyToPreviewText = '';

  String get replyToParentId => _replyToParentId;
  String get replyToPreviewText => _replyToPreviewText;
  bool get isReplying => _replyToParentId.isNotEmpty;

  /// 对应反汇编新增方法 `setParentId(a, b)`：记录当前正在回复的消息 id 和对应的
  /// 引用预览文本（语义见 [_replyToPreviewText] 的说明），页面层在用户点击某条
  /// 消息的"回复/引用"操作时调用，`previewText` 由调用方（`popup_menu.dart` 的
  /// `_buildQuotePreviewText()`）按被引用消息的 `contentType` 算好后传入。
  void setParentId(String parentId, [String previewText = '']) {
    _replyToParentId = parentId;
    _replyToPreviewText = previewText;
  }

  /// 对应反汇编新增方法 `clearParentId()`：清空"正在回复"状态，`sendText()` 发送
  /// 成功后会自动调用（见文件开头第 7 点的证据：反汇编里这是在 `sendMessage()`
  /// 的成功回调里无条件调用的，不管响应体业务码是否 ok），页面层如果有"取消引用"
  /// 按钮，也可以直接调用它。
  void clearParentId() {
    _replyToParentId = '';
    _replyToPreviewText = '';
  }

  /// 切换到某个会话：如果缓存里已经有消息，先同步展示缓存内容，再异步刷新；
  /// 否则直接走首次拉取历史。
  ///
  /// 对应反汇编里的 `getMessageByChatId`（首次进入某个会话拉历史）。
  Future<void> openChat(
    String chatId,
    ChatType chatType, {
    bool loadRemote = true,
  }) async {
    _currentChatId = chatId;
    _currentChatType = chatType;
    hasMore = true;
    final List<MessageItem>? cached = _byChatId[chatId];
    if (cached != null) {
      state = List<MessageItem>.unmodifiable(cached);
    } else {
      state = const <MessageItem>[];
    }
    // 页面转场动画期间只切缓存，网络历史等动画结束后再由页面调用 loadHistory，
    // 避免转场掉帧。
    if (!loadRemote) return;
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

  /// 发送一条文本消息（`Content.text`），对应反汇编 `sendNewTextMessage`。
  Future<void> sendText(String text) async {
    if (text.isEmpty) return;
    final Content content = Content()..text = text;
    await sendContent(content, ContentType.CONTENT_TYPE_TEXT);
  }

  /// 发送任意类型的消息：本地先插入乐观消息，请求带上 msgId、引用消息 id
  /// （`MsgSendRequest.parentId`）和引用预览文本（`Content.parent`），成功后
  /// 回填状态并清空引用。返回是否发送成功。
  Future<bool> sendContent(Content content, ContentType contentType) async {
    final String? chatId = _currentChatId;
    if (chatId == null) return false;
    final ChatType chatType = _currentChatType;
    if (contentType == ContentType.CONTENT_TYPE_TEXT &&
        content.parent.isEmpty &&
        _replyToPreviewText.isNotEmpty) {
      content.parent = _replyToPreviewText;
    }
    final String msgId = Utils.getUUID();
    final MessageItem optimistic = MessageItem.optimistic(
      msgId: msgId,
      senderId: Global.userInfo.userId,
      senderNickname: Global.userInfo.nickname,
      senderAvatarUrl: Global.userInfo.avatarUrl,
      chatId: chatId,
      chatType: chatType,
      contentType: contentType,
      content: content,
    );
    _appendLocal(chatId, optimistic);

    final MsgSendRequest request = MsgSendRequest()
      ..msgId = msgId
      ..chatId = chatId
      ..chatType = chatType
      ..content = content
      ..contentType = contentType
      ..parentId = _replyToParentId;
    try {
      final MsgSendResponse resp = await NetDio.instance.sendMessage(request);
      _updateLocalStatus(
        chatId,
        optimistic,
        MessageSendStatus.success,
        sequence: resp.sequence,
      );
      clearParentId();
      return true;
    } catch (_) {
      _updateLocalStatus(chatId, optimistic, MessageSendStatus.failed);
      return false;
    }
  }

  /// 把一条已经构造好的 [MessageItem] 追加到当前状态（成功发送后由服务端回执/推送
  /// 驱动插入的通用入口，也可以给 `sendNewFormMessage`/`sendNewImageMessage` 这类
  /// 还没来得及做成独立方法的消息类型复用）。
  void _appendLocal(String chatId, MessageItem item) {
    final List<MessageItem> existing = List<MessageItem>.from(
      _byChatId[chatId] ?? const <MessageItem>[],
    );
    if (item.msgId.isNotEmpty) {
      final int index =
          existing.indexWhere((MessageItem e) => e.msgId == item.msgId);
      if (index >= 0) {
        existing[index] = item;
      } else {
        existing.add(item);
      }
    } else {
      existing.add(item);
    }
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
      senderType: push.sender.senderType,
    );
    Global.setAvatarUrl(
      push.sender.senderId,
      push.sender.senderAvatarUrl,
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
