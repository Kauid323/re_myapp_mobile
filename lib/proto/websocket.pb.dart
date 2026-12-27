// lib/proto/websocket.pb.dart -- chat-ws-go 相关 messages from full.proto
// Hand-written to be semantically equivalent to full.proto, using package:protobuf's
// GeneratedMessage API directly (protoc is not available in this environment).
// Field-level /// comments are carried over verbatim from the matching `//` comment
// in full.proto so the original field semantics stay documented.

import 'package:protobuf/protobuf.dart';
import 'package:fixnum/fixnum.dart';

import 'google/protobuf/any.pb.dart';
import 'common/common.pb.dart';
import 'common/common.pbenum.dart';

class WSHeader extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('WSHeader', createEmptyInstance: create)
    ..aOS(1, 'reqId', protoName: 'req_id')
    ..aOS(2, 'cmd', protoName: 'cmd')
    ..hasRequiredFields = false;

  WSHeader._() : super();
  factory WSHeader() => WSHeader._();
  factory WSHeader.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory WSHeader.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  WSHeader clone() => WSHeader()..mergeFromMessage(this);
  @override
  WSHeader copyWith(void Function(WSHeader) updates) => super.copyWith((message) => updates(message as WSHeader)) as WSHeader;
  @override
  BuilderInfo get info_ => _i;
  @override
  WSHeader createEmptyInstance() => create();
  static WSHeader create() => WSHeader._();
  static PbList<WSHeader> createRepeated() => PbList<WSHeader>();
  static WSHeader? _defaultInstance;
  static WSHeader getDefault() => _defaultInstance ??= create()..freeze();

  /// 请求标识码,可以不管
  String get reqId => getField(1) as String;
  set reqId(String v) => setField(1, v);
  bool hasReqId() => hasField(1);
  void clearReqId() => clearField(1);
  /// 操作类型
  String get cmd => getField(2) as String;
  set cmd(String v) => setField(2, v);
  bool hasCmd() => hasField(2);
  void clearCmd() => clearField(2);
}

/// 这里是 Ws 消息的外层
class WSMessage extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('WSMessage', createEmptyInstance: create)
    ..aOM<WSHeader>(1, 'header', subBuilder: WSHeader.create, protoName: 'header')
    ..aOM<Any>(2, 'data', subBuilder: Any.create, protoName: 'data')
    ..hasRequiredFields = false;

  WSMessage._() : super();
  factory WSMessage() => WSMessage._();
  factory WSMessage.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory WSMessage.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  WSMessage clone() => WSMessage()..mergeFromMessage(this);
  @override
  WSMessage copyWith(void Function(WSMessage) updates) => super.copyWith((message) => updates(message as WSMessage)) as WSMessage;
  @override
  BuilderInfo get info_ => _i;
  @override
  WSMessage createEmptyInstance() => create();
  static WSMessage create() => WSMessage._();
  static PbList<WSMessage> createRepeated() => PbList<WSMessage>();
  static WSMessage? _defaultInstance;
  static WSMessage getDefault() => _defaultInstance ??= create()..freeze();

  WSHeader get header => getField(1) as WSHeader;
  set header(WSHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// Any
  Any get data => getField(2) as Any;
  set data(Any v) => setField(2, v);
  bool hasData() => hasField(2);
  void clearData() => clearField(2);
}

/// 心跳包响应
class HeartbeatAckResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('HeartbeatAckResponse', createEmptyInstance: create)
    ..aOM<WSHeader>(1, 'header', subBuilder: WSHeader.create, protoName: 'header')
    ..hasRequiredFields = false;

  HeartbeatAckResponse._() : super();
  factory HeartbeatAckResponse() => HeartbeatAckResponse._();
  factory HeartbeatAckResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory HeartbeatAckResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  HeartbeatAckResponse clone() => HeartbeatAckResponse()..mergeFromMessage(this);
  @override
  HeartbeatAckResponse copyWith(void Function(HeartbeatAckResponse) updates) => super.copyWith((message) => updates(message as HeartbeatAckResponse)) as HeartbeatAckResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  HeartbeatAckResponse createEmptyInstance() => create();
  static HeartbeatAckResponse create() => HeartbeatAckResponse._();
  static PbList<HeartbeatAckResponse> createRepeated() => PbList<HeartbeatAckResponse>();
  static HeartbeatAckResponse? _defaultInstance;
  static HeartbeatAckResponse getDefault() => _defaultInstance ??= create()..freeze();

  /// 响应数据,info.cmd = heartbeat_ack
  WSHeader get header => getField(1) as WSHeader;
  set header(WSHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
}

/// MsgInput 实际上是草稿同步（对应的 cmd: draft_input）
class MsgInput extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('MsgInput', createEmptyInstance: create)
    ..aOS(1, 'chatId', protoName: 'chat_id')
    ..aOS(2, 'input', protoName: 'input')
    ..hasRequiredFields = false;

  MsgInput._() : super();
  factory MsgInput() => MsgInput._();
  factory MsgInput.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory MsgInput.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  MsgInput clone() => MsgInput()..mergeFromMessage(this);
  @override
  MsgInput copyWith(void Function(MsgInput) updates) => super.copyWith((message) => updates(message as MsgInput)) as MsgInput;
  @override
  BuilderInfo get info_ => _i;
  @override
  MsgInput createEmptyInstance() => create();
  static MsgInput create() => MsgInput._();
  static PbList<MsgInput> createRepeated() => PbList<MsgInput>();
  static MsgInput? _defaultInstance;
  static MsgInput getDefault() => _defaultInstance ??= create()..freeze();

  /// 对象ID
  String get chatId => getField(1) as String;
  set chatId(String v) => setField(1, v);
  bool hasChatId() => hasField(1);
  void clearChatId() => clearField(1);
  /// 草稿内容,注意是覆盖不是合并也不是追加
  String get input => getField(2) as String;
  set input(String v) => setField(2, v);
  bool hasInput() => hasField(2);
  void clearInput() => clearField(2);
}

/// 对应 cmd: push_message / edit_message / blocked_message。edit_message 客户端处理时使用字段: 1,4,6,7；blocked_message 使用字段: 1,4
class PushMessage extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('PushMessage', createEmptyInstance: create)
    ..aOS(1, 'msgId', protoName: 'msg_id')
    ..aOM<Sender>(2, 'sender', subBuilder: Sender.create, protoName: 'sender')
    ..aOS(3, 'recvId', protoName: 'recv_id')
    ..aOS(4, 'chatId', protoName: 'chat_id')
    ..a<ChatType>(5, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOM<Content>(6, 'content', subBuilder: Content.create, protoName: 'content')
    ..a<ContentType>(7, 'contentType', PbFieldType.OE, defaultOrMaker: ContentType.CONTENT_TYPE_UNKNOWN, valueOf: ContentType.valueOf, enumValues: ContentType.values, protoName: 'content_type')
    ..aInt64(8, 'sendTime', protoName: 'send_time')
    ..aOM<Instruction1>(9, 'instruction', subBuilder: Instruction1.create, protoName: 'instruction')
    ..aInt64(10, 'isRecall', protoName: 'is_recall')
    ..aOS(11, 'parentId', protoName: 'parent_id')
    ..aInt64(12, 'sequence', protoName: 'sequence')
    ..aInt64(13, 'updateTime', protoName: 'update_time')
    ..aInt64(14, 'editTime', protoName: 'edit_time')
    ..hasRequiredFields = false;

  PushMessage._() : super();
  factory PushMessage() => PushMessage._();
  factory PushMessage.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory PushMessage.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  PushMessage clone() => PushMessage()..mergeFromMessage(this);
  @override
  PushMessage copyWith(void Function(PushMessage) updates) => super.copyWith((message) => updates(message as PushMessage)) as PushMessage;
  @override
  BuilderInfo get info_ => _i;
  @override
  PushMessage createEmptyInstance() => create();
  static PushMessage create() => PushMessage._();
  static PbList<PushMessage> createRepeated() => PbList<PushMessage>();
  static PushMessage? _defaultInstance;
  static PushMessage getDefault() => _defaultInstance ??= create()..freeze();

  String get msgId => getField(1) as String;
  set msgId(String v) => setField(1, v);
  bool hasMsgId() => hasField(1);
  void clearMsgId() => clearField(1);
  /// 发送者信息
  Sender get sender => getField(2) as Sender;
  set sender(Sender v) => setField(2, v);
  bool hasSender() => hasField(2);
  void clearSender() => clearField(2);
  /// 接收者 ID,不知道为啥到编辑这里就和 4 一样了
  String get recvId => getField(3) as String;
  set recvId(String v) => setField(3, v);
  bool hasRecvId() => hasField(3);
  void clearRecvId() => clearField(3);
  /// 会话 ID
  String get chatId => getField(4) as String;
  set chatId(String v) => setField(4, v);
  bool hasChatId() => hasField(4);
  void clearChatId() => clearField(4);
  /// 会话类型
  ChatType get chatType => getField(5) as ChatType;
  set chatType(ChatType v) => setField(5, v);
  bool hasChatType() => hasField(5);
  void clearChatType() => clearField(5);
  /// 消息内容,注意编辑消息的会话内容和发送消息可以共用但是编辑消息有缺失
  Content get content => getField(6) as Content;
  set content(Content v) => setField(6, v);
  bool hasContent() => hasField(6);
  void clearContent() => clearField(6);
  ContentType get contentType => getField(7) as ContentType;
  set contentType(ContentType v) => setField(7, v);
  bool hasContentType() => hasField(7);
  void clearContentType() => clearField(7);
  /// 时间戳(毫秒)
  Int64 get sendTime => getField(8) as Int64;
  set sendTime(Int64 v) => setField(8, v);
  bool hasSendTime() => hasField(8);
  void clearSendTime() => clearField(8);
  /// 指令
  Instruction1 get instruction => getField(9) as Instruction1;
  set instruction(Instruction1 v) => setField(9, v);
  bool hasInstruction() => hasField(9);
  void clearInstruction() => clearField(9);
  /// 撤回消息时间,和8差别不大
  Int64 get isRecall => getField(10) as Int64;
  set isRecall(Int64 v) => setField(10, v);
  bool hasIsRecall() => hasField(10);
  void clearIsRecall() => clearField(10);
  /// 引用消息ID
  String get parentId => getField(11) as String;
  set parentId(String v) => setField(11, v);
  bool hasParentId() => hasField(11);
  void clearParentId() => clearField(11);
  /// 消息序列,在撤回时也是被撤回消息的序列,注意撤回消息存在部分字段缺失
  Int64 get sequence => getField(12) as Int64;
  set sequence(Int64 v) => setField(12, v);
  bool hasSequence() => hasField(12);
  void clearSequence() => clearField(12);
  Int64 get updateTime => getField(13) as Int64;
  set updateTime(Int64 v) => setField(13, v);
  bool hasUpdateTime() => hasField(13);
  void clearUpdateTime() => clearField(13);
  /// 编辑时间,只有编辑消息有此项
  Int64 get editTime => getField(14) as Int64;
  set editTime(Int64 v) => setField(14, v);
  bool hasEditTime() => hasField(14);
  void clearEditTime() => clearField(14);
}

/// 有人邀请我
class InviteApplyResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('InviteApplyResponse', createEmptyInstance: create)
    ..aOM<WSHeader>(1, 'header', subBuilder: WSHeader.create, protoName: 'header')
    ..hasRequiredFields = false;

  InviteApplyResponse._() : super();
  factory InviteApplyResponse() => InviteApplyResponse._();
  factory InviteApplyResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory InviteApplyResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  InviteApplyResponse clone() => InviteApplyResponse()..mergeFromMessage(this);
  @override
  InviteApplyResponse copyWith(void Function(InviteApplyResponse) updates) => super.copyWith((message) => updates(message as InviteApplyResponse)) as InviteApplyResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  InviteApplyResponse createEmptyInstance() => create();
  static InviteApplyResponse create() => InviteApplyResponse._();
  static PbList<InviteApplyResponse> createRepeated() => PbList<InviteApplyResponse>();
  static InviteApplyResponse? _defaultInstance;
  static InviteApplyResponse getDefault() => _defaultInstance ??= create()..freeze();

  /// info.cmd = invite_apply
  WSHeader get header => getField(1) as WSHeader;
  set header(WSHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
}

/// 流式消息（对应 cmd: stream_message）
class StreamMessage extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('StreamMessage', createEmptyInstance: create)
    ..aOS(1, 'msgId', protoName: 'msg_id')
    ..aOS(2, 'recvId', protoName: 'recv_id')
    ..aOS(3, 'chatId', protoName: 'chat_id')
    ..aOS(4, 'text', protoName: 'text')
    ..hasRequiredFields = false;

  StreamMessage._() : super();
  factory StreamMessage() => StreamMessage._();
  factory StreamMessage.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory StreamMessage.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  StreamMessage clone() => StreamMessage()..mergeFromMessage(this);
  @override
  StreamMessage copyWith(void Function(StreamMessage) updates) => super.copyWith((message) => updates(message as StreamMessage)) as StreamMessage;
  @override
  BuilderInfo get info_ => _i;
  @override
  StreamMessage createEmptyInstance() => create();
  static StreamMessage create() => StreamMessage._();
  static PbList<StreamMessage> createRepeated() => PbList<StreamMessage>();
  static StreamMessage? _defaultInstance;
  static StreamMessage getDefault() => _defaultInstance ??= create()..freeze();

  /// 消息 ID
  String get msgId => getField(1) as String;
  set msgId(String v) => setField(1, v);
  bool hasMsgId() => hasField(1);
  void clearMsgId() => clearField(1);
  /// 接收者 ID,群聊的时为群聊的 ID,私聊是自己的 ID
  String get recvId => getField(2) as String;
  set recvId(String v) => setField(2, v);
  bool hasRecvId() => hasField(2);
  void clearRecvId() => clearField(2);
  /// 会话 ID
  String get chatId => getField(3) as String;
  set chatId(String v) => setField(3, v);
  bool hasChatId() => hasField(3);
  void clearChatId() => clearField(3);
  /// 需要追加的消息内容
  String get text => getField(4) as String;
  set text(String v) => setField(4, v);
  bool hasText() => hasField(4);
  void clearText() => clearField(4);
}

/// 语音消息（对应 cmd: live_*）
class LiveMessage extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('LiveMessage', createEmptyInstance: create)
    ..aOS(1, 'roomId', protoName: 'room_id')
    ..aOS(2, 'userId', protoName: 'user_id')
    ..aOS(3, 'chatId', protoName: 'chat_id')
    ..a<ChatType>(4, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOS(5, 'typ', protoName: 'typ')
    ..aOS(6, 'data', protoName: 'data')
    ..hasRequiredFields = false;

  LiveMessage._() : super();
  factory LiveMessage() => LiveMessage._();
  factory LiveMessage.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory LiveMessage.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  LiveMessage clone() => LiveMessage()..mergeFromMessage(this);
  @override
  LiveMessage copyWith(void Function(LiveMessage) updates) => super.copyWith((message) => updates(message as LiveMessage)) as LiveMessage;
  @override
  BuilderInfo get info_ => _i;
  @override
  LiveMessage createEmptyInstance() => create();
  static LiveMessage create() => LiveMessage._();
  static PbList<LiveMessage> createRepeated() => PbList<LiveMessage>();
  static LiveMessage? _defaultInstance;
  static LiveMessage getDefault() => _defaultInstance ??= create()..freeze();

  /// 语音消息 ID
  String get roomId => getField(1) as String;
  set roomId(String v) => setField(1, v);
  bool hasRoomId() => hasField(1);
  void clearRoomId() => clearField(1);
  String get userId => getField(2) as String;
  set userId(String v) => setField(2, v);
  bool hasUserId() => hasField(2);
  void clearUserId() => clearField(2);
  String get chatId => getField(3) as String;
  set chatId(String v) => setField(3, v);
  bool hasChatId() => hasField(3);
  void clearChatId() => clearField(3);
  ChatType get chatType => getField(4) as ChatType;
  set chatType(ChatType v) => setField(4, v);
  bool hasChatType() => hasField(4);
  void clearChatType() => clearField(4);
  /// 指令,例如 live_video_user_hang_up
  String get typ => getField(5) as String;
  set typ(String v) => setField(5, v);
  bool hasTyp() => hasField(5);
  void clearTyp() => clearField(5);
  String get data => getField(6) as String;
  set data(String v) => setField(6, v);
  bool hasData() => hasField(6);
  void clearData() => clearField(6);
}

/// 文件发送/私聊语音（对应 cmd: file_send_message）
class FileSend extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('FileSend', createEmptyInstance: create)
    ..aOS(1, 'userId', protoName: 'user_id')
    ..aOS(2, 'chatId', protoName: 'chat_id')
    ..a<ChatType>(3, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOS(4, 'typ', protoName: 'typ')
    ..aOS(5, 'data', protoName: 'data')
    ..aOS(6, 'sendDid', protoName: 'send_did')
    ..aOS(7, 'sessionId', protoName: 'session_id')
    ..hasRequiredFields = false;

  FileSend._() : super();
  factory FileSend() => FileSend._();
  factory FileSend.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory FileSend.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  FileSend clone() => FileSend()..mergeFromMessage(this);
  @override
  FileSend copyWith(void Function(FileSend) updates) => super.copyWith((message) => updates(message as FileSend)) as FileSend;
  @override
  BuilderInfo get info_ => _i;
  @override
  FileSend createEmptyInstance() => create();
  static FileSend create() => FileSend._();
  static PbList<FileSend> createRepeated() => PbList<FileSend>();
  static FileSend? _defaultInstance;
  static FileSend getDefault() => _defaultInstance ??= create()..freeze();

  String get userId => getField(1) as String;
  set userId(String v) => setField(1, v);
  bool hasUserId() => hasField(1);
  void clearUserId() => clearField(1);
  String get chatId => getField(2) as String;
  set chatId(String v) => setField(2, v);
  bool hasChatId() => hasField(2);
  void clearChatId() => clearField(2);
  ChatType get chatType => getField(3) as ChatType;
  set chatType(ChatType v) => setField(3, v);
  bool hasChatType() => hasField(3);
  void clearChatType() => clearField(3);
  String get typ => getField(4) as String;
  set typ(String v) => setField(4, v);
  bool hasTyp() => hasField(4);
  void clearTyp() => clearField(4);
  String get data => getField(5) as String;
  set data(String v) => setField(5, v);
  bool hasData() => hasField(5);
  void clearData() => clearField(5);
  String get sendDid => getField(6) as String;
  set sendDid(String v) => setField(6, v);
  bool hasSendDid() => hasField(6);
  void clearSendDid() => clearField(6);
  String get sessionId => getField(7) as String;
  set sessionId(String v) => setField(7, v);
  bool hasSessionId() => hasField(7);
  void clearSessionId() => clearField(7);
}

/// 风险警告（？）（对应 cmd: risk_warning）
class RiskWarningMessage extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('RiskWarningMessage', createEmptyInstance: create)
    ..aOS(1, 'chatId', protoName: 'chat_id')
    ..a<ChatType>(2, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOS(3, 'content', protoName: 'content')
    ..hasRequiredFields = false;

  RiskWarningMessage._() : super();
  factory RiskWarningMessage() => RiskWarningMessage._();
  factory RiskWarningMessage.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory RiskWarningMessage.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  RiskWarningMessage clone() => RiskWarningMessage()..mergeFromMessage(this);
  @override
  RiskWarningMessage copyWith(void Function(RiskWarningMessage) updates) => super.copyWith((message) => updates(message as RiskWarningMessage)) as RiskWarningMessage;
  @override
  BuilderInfo get info_ => _i;
  @override
  RiskWarningMessage createEmptyInstance() => create();
  static RiskWarningMessage create() => RiskWarningMessage._();
  static PbList<RiskWarningMessage> createRepeated() => PbList<RiskWarningMessage>();
  static RiskWarningMessage? _defaultInstance;
  static RiskWarningMessage getDefault() => _defaultInstance ??= create()..freeze();

  String get chatId => getField(1) as String;
  set chatId(String v) => setField(1, v);
  bool hasChatId() => hasField(1);
  void clearChatId() => clearField(1);
  ChatType get chatType => getField(2) as ChatType;
  set chatType(ChatType v) => setField(2, v);
  bool hasChatType() => hasField(2);
  void clearChatType() => clearField(2);
  String get content => getField(3) as String;
  set content(String v) => setField(3, v);
  bool hasContent() => hasField(3);
  void clearContent() => clearField(3);
}

/// 风险警告（？）（对应 cmd: group_live_invite_add）
class LiveInviteMessage extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('LiveInviteMessage', createEmptyInstance: create)
    ..aOS(1, 'roomId', protoName: 'room_id')
    ..aOS(2, 'userId', protoName: 'user_id')
    ..aOS(3, 'chatId', protoName: 'chat_id')
    ..a<ChatType>(4, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOS(5, 'typ', protoName: 'typ')
    ..aOS(6, 'token', protoName: 'token')
    ..aOS(7, 'avatarUrl', protoName: 'avatar_url')
    ..aOS(8, 'nickname', protoName: 'nickname')
    ..hasRequiredFields = false;

  LiveInviteMessage._() : super();
  factory LiveInviteMessage() => LiveInviteMessage._();
  factory LiveInviteMessage.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory LiveInviteMessage.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  LiveInviteMessage clone() => LiveInviteMessage()..mergeFromMessage(this);
  @override
  LiveInviteMessage copyWith(void Function(LiveInviteMessage) updates) => super.copyWith((message) => updates(message as LiveInviteMessage)) as LiveInviteMessage;
  @override
  BuilderInfo get info_ => _i;
  @override
  LiveInviteMessage createEmptyInstance() => create();
  static LiveInviteMessage create() => LiveInviteMessage._();
  static PbList<LiveInviteMessage> createRepeated() => PbList<LiveInviteMessage>();
  static LiveInviteMessage? _defaultInstance;
  static LiveInviteMessage getDefault() => _defaultInstance ??= create()..freeze();

  String get roomId => getField(1) as String;
  set roomId(String v) => setField(1, v);
  bool hasRoomId() => hasField(1);
  void clearRoomId() => clearField(1);
  String get userId => getField(2) as String;
  set userId(String v) => setField(2, v);
  bool hasUserId() => hasField(2);
  void clearUserId() => clearField(2);
  String get chatId => getField(3) as String;
  set chatId(String v) => setField(3, v);
  bool hasChatId() => hasField(3);
  void clearChatId() => clearField(3);
  ChatType get chatType => getField(4) as ChatType;
  set chatType(ChatType v) => setField(4, v);
  bool hasChatType() => hasField(4);
  void clearChatType() => clearField(4);
  String get typ => getField(5) as String;
  set typ(String v) => setField(5, v);
  bool hasTyp() => hasField(5);
  void clearTyp() => clearField(5);
  String get token => getField(6) as String;
  set token(String v) => setField(6, v);
  bool hasToken() => hasField(6);
  void clearToken() => clearField(6);
  String get avatarUrl => getField(7) as String;
  set avatarUrl(String v) => setField(7, v);
  bool hasAvatarUrl() => hasField(7);
  void clearAvatarUrl() => clearField(7);
  String get nickname => getField(8) as String;
  set nickname(String v) => setField(8, v);
  bool hasNickname() => hasField(8);
  void clearNickname() => clearField(8);
}

/// 通用消息（？）（对应 cmd: new, bye, offer, answer, candidate, leave, keepalive）
class CommonMessage extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('CommonMessage', createEmptyInstance: create)
    ..aOS(1, 'userId', protoName: 'user_id')
    ..aOS(2, 'otherId', protoName: 'other_id')
    ..aOS(3, 'info', protoName: 'info')
    ..aOS(4, 'typ', protoName: 'typ')
    ..hasRequiredFields = false;

  CommonMessage._() : super();
  factory CommonMessage() => CommonMessage._();
  factory CommonMessage.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CommonMessage.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  CommonMessage clone() => CommonMessage()..mergeFromMessage(this);
  @override
  CommonMessage copyWith(void Function(CommonMessage) updates) => super.copyWith((message) => updates(message as CommonMessage)) as CommonMessage;
  @override
  BuilderInfo get info_ => _i;
  @override
  CommonMessage createEmptyInstance() => create();
  static CommonMessage create() => CommonMessage._();
  static PbList<CommonMessage> createRepeated() => PbList<CommonMessage>();
  static CommonMessage? _defaultInstance;
  static CommonMessage getDefault() => _defaultInstance ??= create()..freeze();

  String get userId => getField(1) as String;
  set userId(String v) => setField(1, v);
  bool hasUserId() => hasField(1);
  void clearUserId() => clearField(1);
  String get otherId => getField(2) as String;
  set otherId(String v) => setField(2, v);
  bool hasOtherId() => hasField(2);
  void clearOtherId() => clearField(2);
  String get info => getField(3) as String;
  set info(String v) => setField(3, v);
  bool hasInfo() => hasField(3);
  void clearInfo() => clearField(3);
  String get typ => getField(4) as String;
  set typ(String v) => setField(4, v);
  bool hasTyp() => hasField(4);
  void clearTyp() => clearField(4);
}

/// 更新会话名称（对应 cmd: updateChatName）
class UpdateChatName extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('UpdateChatName', createEmptyInstance: create)
    ..aOS(1, 'chatId', protoName: 'chat_id')
    ..a<ChatType>(2, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOS(3, 'name', protoName: 'name')
    ..hasRequiredFields = false;

  UpdateChatName._() : super();
  factory UpdateChatName() => UpdateChatName._();
  factory UpdateChatName.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory UpdateChatName.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  UpdateChatName clone() => UpdateChatName()..mergeFromMessage(this);
  @override
  UpdateChatName copyWith(void Function(UpdateChatName) updates) => super.copyWith((message) => updates(message as UpdateChatName)) as UpdateChatName;
  @override
  BuilderInfo get info_ => _i;
  @override
  UpdateChatName createEmptyInstance() => create();
  static UpdateChatName create() => UpdateChatName._();
  static PbList<UpdateChatName> createRepeated() => PbList<UpdateChatName>();
  static UpdateChatName? _defaultInstance;
  static UpdateChatName getDefault() => _defaultInstance ??= create()..freeze();

  String get chatId => getField(1) as String;
  set chatId(String v) => setField(1, v);
  bool hasChatId() => hasField(1);
  void clearChatId() => clearField(1);
  ChatType get chatType => getField(2) as ChatType;
  set chatType(ChatType v) => setField(2, v);
  bool hasChatType() => hasField(2);
  void clearChatType() => clearField(2);
  String get name => getField(3) as String;
  set name(String v) => setField(3, v);
  bool hasName() => hasField(3);
  void clearName() => clearField(3);
}

/// 更新会话头像（对应 cmd: updateChatAvatar）
class UpdateChatAvatar extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('UpdateChatAvatar', createEmptyInstance: create)
    ..aOS(1, 'chatId', protoName: 'chat_id')
    ..a<ChatType>(2, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOS(3, 'avatarUrl', protoName: 'avatar_url')
    ..hasRequiredFields = false;

  UpdateChatAvatar._() : super();
  factory UpdateChatAvatar() => UpdateChatAvatar._();
  factory UpdateChatAvatar.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory UpdateChatAvatar.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  UpdateChatAvatar clone() => UpdateChatAvatar()..mergeFromMessage(this);
  @override
  UpdateChatAvatar copyWith(void Function(UpdateChatAvatar) updates) => super.copyWith((message) => updates(message as UpdateChatAvatar)) as UpdateChatAvatar;
  @override
  BuilderInfo get info_ => _i;
  @override
  UpdateChatAvatar createEmptyInstance() => create();
  static UpdateChatAvatar create() => UpdateChatAvatar._();
  static PbList<UpdateChatAvatar> createRepeated() => PbList<UpdateChatAvatar>();
  static UpdateChatAvatar? _defaultInstance;
  static UpdateChatAvatar getDefault() => _defaultInstance ??= create()..freeze();

  String get chatId => getField(1) as String;
  set chatId(String v) => setField(1, v);
  bool hasChatId() => hasField(1);
  void clearChatId() => clearField(1);
  ChatType get chatType => getField(2) as ChatType;
  set chatType(ChatType v) => setField(2, v);
  bool hasChatType() => hasField(2);
  void clearChatType() => clearField(2);
  String get avatarUrl => getField(3) as String;
  set avatarUrl(String v) => setField(3, v);
  bool hasAvatarUrl() => hasField(3);
  void clearAvatarUrl() => clearField(3);
}
