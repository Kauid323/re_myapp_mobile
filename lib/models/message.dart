import 'package:myapp_mobile/proto/common/common.pb.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/message.pb.dart';

/// 消息本地发送状态（纯 UI 概念，不是服务端字段）。
enum MessageSendStatus { sending, success, failed }

/// 聊天消息的 UI 层模型。
///
/// 对应反汇编 `models/message.dart` 中的 `class MessageItem`（class id 597,
/// size 0x30）——反汇编里这个类完全是空壳，没有任何字段/方法体信息可供还原
/// （符合 CONTRACT.md 0.4 节描述的情况）。这里按 CONTRACT.md 第 4 节给出的
/// 字段列表，并参考 `proto/message.pb.dart` 里的 `MsgListResponseMsgItem`
/// （对应 full.proto 第 506 行）重新设计出一个语义合理、可编译的实现。
class MessageItem {
  MessageItem({
    required this.msgId,
    required this.senderId,
    required this.senderNickname,
    required this.senderAvatarUrl,
    required this.chatId,
    required this.chatType,
    required this.contentType,
    required this.content,
    required this.sendTime,
    this.sendStatus = MessageSendStatus.success,
    this.sequence = 0,
    this.isRecall = false,
    this.parentId = '',
    this.senderType = SenderType.SENDER_TYPE_UNKNOWN,
  });

  /// 消息 ID。
  final String msgId;

  final String senderId;
  final String senderNickname;
  final String senderAvatarUrl;

  /// 所属会话 ID / 类型。
  ///
  /// 注意：`MsgListResponseMsgItem` 本身不带 chat_id / chat_type 字段
  /// （它们是请求消息列表接口时的入参，不是消息体字段），所以
  /// [MessageItem.fromProto] 需要调用方把当前会话上下文（chatId/chatType）
  /// 传进来，不是从 proto 对象里直接取的。
  final String chatId;
  final ChatType chatType;

  final ContentType contentType;

  /// 消息内容。直接复用 proto 的 [Content]（文本/图片/文件/视频/语音等都是
  /// 按字段区分，没有必要在 UI 层再包一层重复的内容模型）。
  final Content content;

  /// 发送时间戳（毫秒）。
  final int sendTime;

  /// 本地发送状态：仅用于本地刚发出去、还没收到服务端回执的消息；从服务端
  /// 拉取历史消息时一律是 [MessageSendStatus.success]。
  MessageSendStatus sendStatus;

  final int sequence;
  final bool isRecall;
  final String parentId;

  /// 发送者类型（BOT 时消息旁展示机器人标识）。
  final SenderType senderType;

  /// 引用这条消息时附带的预览文本。
  String get quotePreview {
    switch (contentType) {
      case ContentType.CONTENT_TYPE_TEXT:
        return '$senderNickname:${content.text}';
      case ContentType.CONTENT_TYPE_IMAGE:
        return '图片消息';
      case ContentType.CONTENT_TYPE_MARKDOWN:
        return 'MARKDOWN消息';
      case ContentType.CONTENT_TYPE_FILE:
        return '文件消息';
      case ContentType.CONTENT_TYPE_FORM:
        return '表单消息';
      default:
        return '';
    }
  }

  /// 从服务端返回的 [MsgListResponseMsgItem] 构造 UI 模型。
  ///
  /// [chatId] / [chatType] 由调用方（当前所在会话的上下文）传入，见上面
  /// 关于 chatId/chatType 的说明。
  factory MessageItem.fromProto(
    MsgListResponseMsgItem item, {
    required String chatId,
    required ChatType chatType,
  }) {
    return MessageItem(
      msgId: item.msgId,
      senderId: item.sender.senderId,
      senderNickname: item.sender.senderNickname,
      senderAvatarUrl: item.sender.senderAvatarUrl,
      chatId: chatId,
      chatType: chatType,
      contentType: item.contentType,
      content: item.content,
      sendTime: item.sendTime.toInt(),
      sequence: item.sequence.toInt(),
      isRecall: item.isRecall.toInt() != 0,
      parentId: item.parentId,
      senderType: item.sender.senderType,
      sendStatus: MessageSendStatus.success,
    );
  }

  /// 构造一条"本地刚发出、还在发送中"的消息（例如发送文本消息时，先在
  /// 界面上乐观展示一条 [MessageSendStatus.sending] 状态的消息，等服务端
  /// 确认后再更新状态）。
  ///
  /// TODO(rebuild): 具体乐观更新的业务流程（比如临时 msgId 如何生成、
  /// 发送失败后如何重试）在反汇编里是空壳，这里只提供一个最小可用的构造方法。
  factory MessageItem.optimistic({
    required String senderId,
    required String senderNickname,
    required String senderAvatarUrl,
    required String chatId,
    required ChatType chatType,
    required ContentType contentType,
    required Content content,
    String? msgId,
  }) {
    return MessageItem(
      msgId: msgId ?? '',
      senderId: senderId,
      senderNickname: senderNickname,
      senderAvatarUrl: senderAvatarUrl,
      chatId: chatId,
      chatType: chatType,
      contentType: contentType,
      content: content,
      sendTime: DateTime.now().millisecondsSinceEpoch,
      sendStatus: MessageSendStatus.sending,
    );
  }
}
