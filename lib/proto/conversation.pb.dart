// lib/proto/conversation.pb.dart -- Conversation 相关 messages from full.proto
// Hand-written to be semantically equivalent to full.proto, using package:protobuf's
// GeneratedMessage API directly (protoc is not available in this environment).
// Field-level /// comments are carried over verbatim from the matching `//` comment
// in full.proto so the original field semantics stay documented.

import 'package:protobuf/protobuf.dart';
import 'package:fixnum/fixnum.dart';

import 'common/common.pb.dart';
import 'common/common.pbenum.dart';

/// JoinGroupListRequest 的嵌套 Data 消息
class JoinGroupListRequest_Data extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('JoinGroupListRequest_Data', createEmptyInstance: create)
    ..a<int>(1, 'size', PbFieldType.O3, protoName: 'size')
    ..a<int>(2, 'page', PbFieldType.O3, protoName: 'page')
    ..hasRequiredFields = false;

  JoinGroupListRequest_Data._() : super();
  factory JoinGroupListRequest_Data() => JoinGroupListRequest_Data._();
  factory JoinGroupListRequest_Data.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory JoinGroupListRequest_Data.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  JoinGroupListRequest_Data clone() => JoinGroupListRequest_Data()..mergeFromMessage(this);
  @override
  JoinGroupListRequest_Data copyWith(void Function(JoinGroupListRequest_Data) updates) => super.copyWith((message) => updates(message as JoinGroupListRequest_Data)) as JoinGroupListRequest_Data;
  @override
  BuilderInfo get info_ => _i;
  @override
  JoinGroupListRequest_Data createEmptyInstance() => create();
  static JoinGroupListRequest_Data create() => JoinGroupListRequest_Data._();
  static PbList<JoinGroupListRequest_Data> createRepeated() => PbList<JoinGroupListRequest_Data>();
  static JoinGroupListRequest_Data? _defaultInstance;
  static JoinGroupListRequest_Data getDefault() => _defaultInstance ??= create()..freeze();

  /// 分页大小
  int get size => getField(1) as int;
  set size(int v) => setField(1, v);
  bool hasSize() => hasField(1);
  void clearSize() => clearField(1);
  /// 页数
  int get page => getField(2) as int;
  set page(int v) => setField(2, v);
  bool hasPage() => hasField(2);
  void clearPage() => clearField(2);
}

/// 获取加入的群列表
class JoinGroupListRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('JoinGroupListRequest', createEmptyInstance: create)
    ..aOM<JoinGroupListRequest_Data>(2, 'data', subBuilder: JoinGroupListRequest_Data.create, protoName: 'data')
    ..aOS(3, 'botId', protoName: 'bot_id')
    ..aOS(4, 'keywords', protoName: 'keywords')
    ..hasRequiredFields = false;

  JoinGroupListRequest._() : super();
  factory JoinGroupListRequest() => JoinGroupListRequest._();
  factory JoinGroupListRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory JoinGroupListRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  JoinGroupListRequest clone() => JoinGroupListRequest()..mergeFromMessage(this);
  @override
  JoinGroupListRequest copyWith(void Function(JoinGroupListRequest) updates) => super.copyWith((message) => updates(message as JoinGroupListRequest)) as JoinGroupListRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  JoinGroupListRequest createEmptyInstance() => create();
  static JoinGroupListRequest create() => JoinGroupListRequest._();
  static PbList<JoinGroupListRequest> createRepeated() => PbList<JoinGroupListRequest>();
  static JoinGroupListRequest? _defaultInstance;
  static JoinGroupListRequest getDefault() => _defaultInstance ??= create()..freeze();

  JoinGroupListRequest_Data get data => getField(2) as JoinGroupListRequest_Data;
  set data(JoinGroupListRequest_Data v) => setField(2, v);
  bool hasData() => hasField(2);
  void clearData() => clearField(2);
  /// 机器人 ID
  String get botId => getField(3) as String;
  set botId(String v) => setField(3, v);
  bool hasBotId() => hasField(3);
  void clearBotId() => clearField(3);
  /// 搜索关键词
  String get keywords => getField(4) as String;
  set keywords(String v) => setField(4, v);
  bool hasKeywords() => hasField(4);
  void clearKeywords() => clearField(4);
}

/// JoinGroupListResponse 的嵌套 Group 消息（与 common.pb.dart 的 Group 不同）
class JoinGroupListResponse_Group extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('JoinGroupListResponse_Group', createEmptyInstance: create)
    ..aOS(1, 'id', protoName: 'id')
    ..aOS(2, 'name', protoName: 'name')
    ..aOS(3, 'avatarUrl', protoName: 'avatar_url')
    ..hasRequiredFields = false;

  JoinGroupListResponse_Group._() : super();
  factory JoinGroupListResponse_Group() => JoinGroupListResponse_Group._();
  factory JoinGroupListResponse_Group.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory JoinGroupListResponse_Group.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  JoinGroupListResponse_Group clone() => JoinGroupListResponse_Group()..mergeFromMessage(this);
  @override
  JoinGroupListResponse_Group copyWith(void Function(JoinGroupListResponse_Group) updates) => super.copyWith((message) => updates(message as JoinGroupListResponse_Group)) as JoinGroupListResponse_Group;
  @override
  BuilderInfo get info_ => _i;
  @override
  JoinGroupListResponse_Group createEmptyInstance() => create();
  static JoinGroupListResponse_Group create() => JoinGroupListResponse_Group._();
  static PbList<JoinGroupListResponse_Group> createRepeated() => PbList<JoinGroupListResponse_Group>();
  static JoinGroupListResponse_Group? _defaultInstance;
  static JoinGroupListResponse_Group getDefault() => _defaultInstance ??= create()..freeze();

  /// 群聊 ID
  String get id => getField(1) as String;
  set id(String v) => setField(1, v);
  bool hasId() => hasField(1);
  void clearId() => clearField(1);
  /// 群聊名称
  String get name => getField(2) as String;
  set name(String v) => setField(2, v);
  bool hasName() => hasField(2);
  void clearName() => clearField(2);
  /// 头像 URL
  String get avatarUrl => getField(3) as String;
  set avatarUrl(String v) => setField(3, v);
  bool hasAvatarUrl() => hasField(3);
  void clearAvatarUrl() => clearField(3);
}

class JoinGroupListResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('JoinGroupListResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..pc<JoinGroupListResponse_Group>(2, 'group', PbFieldType.PM, subBuilder: JoinGroupListResponse_Group.create, protoName: 'group')
    ..a<int>(3, 'total', PbFieldType.O3, protoName: 'total')
    ..hasRequiredFields = false;

  JoinGroupListResponse._() : super();
  factory JoinGroupListResponse() => JoinGroupListResponse._();
  factory JoinGroupListResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory JoinGroupListResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  JoinGroupListResponse clone() => JoinGroupListResponse()..mergeFromMessage(this);
  @override
  JoinGroupListResponse copyWith(void Function(JoinGroupListResponse) updates) => super.copyWith((message) => updates(message as JoinGroupListResponse)) as JoinGroupListResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  JoinGroupListResponse createEmptyInstance() => create();
  static JoinGroupListResponse create() => JoinGroupListResponse._();
  static PbList<JoinGroupListResponse> createRepeated() => PbList<JoinGroupListResponse>();
  static JoinGroupListResponse? _defaultInstance;
  static JoinGroupListResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  List<JoinGroupListResponse_Group> get group => getField(2) as List<JoinGroupListResponse_Group>;
  /// 总数
  int get total => getField(3) as int;
  set total(int v) => setField(3, v);
  bool hasTotal() => hasField(3);
  void clearTotal() => clearField(3);
}

/// 获取对话列表
class ConversationListRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('ConversationListRequest', createEmptyInstance: create)
    ..aOM<RequestHeader>(1, 'header', subBuilder: RequestHeader.create, protoName: 'header')
    ..aOM<RequestPagination>(2, 'pagination', subBuilder: RequestPagination.create, protoName: 'pagination')
    ..aOS(3, 'hash', protoName: 'hash')
    ..hasRequiredFields = false;

  ConversationListRequest._() : super();
  factory ConversationListRequest() => ConversationListRequest._();
  factory ConversationListRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ConversationListRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  ConversationListRequest clone() => ConversationListRequest()..mergeFromMessage(this);
  @override
  ConversationListRequest copyWith(void Function(ConversationListRequest) updates) => super.copyWith((message) => updates(message as ConversationListRequest)) as ConversationListRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  ConversationListRequest createEmptyInstance() => create();
  static ConversationListRequest create() => ConversationListRequest._();
  static PbList<ConversationListRequest> createRepeated() => PbList<ConversationListRequest>();
  static ConversationListRequest? _defaultInstance;
  static ConversationListRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestHeader get header => getField(1) as RequestHeader;
  set header(RequestHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  RequestPagination get pagination => getField(2) as RequestPagination;
  set pagination(RequestPagination v) => setField(2, v);
  bool hasPagination() => hasField(2);
  void clearPagination() => clearField(2);
  /// 上次获取对话的 MD5, 如果与服务端一致则返回空列表
  String get hash => getField(3) as String;
  set hash(String v) => setField(3, v);
  bool hasHash() => hasField(3);
  void clearHash() => clearField(3);
}

class AtRecord extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('AtRecord', createEmptyInstance: create)
    ..aInt64(1, 'id', protoName: 'id')
    ..aOS(2, 'userId', protoName: 'user_id')
    ..aOS(3, 'nickname', protoName: 'nickname')
    ..aOS(4, 'chatId', protoName: 'chat_id')
    ..aOS(5, 'messageContent', protoName: 'message_content')
    ..aOS(6, 'sourceId', protoName: 'source_id')
    ..aOS(7, 'sourceNickname', protoName: 'source_nickname')
    ..aInt64(8, 'sequence', protoName: 'sequence')
    ..hasRequiredFields = false;

  AtRecord._() : super();
  factory AtRecord() => AtRecord._();
  factory AtRecord.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory AtRecord.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  AtRecord clone() => AtRecord()..mergeFromMessage(this);
  @override
  AtRecord copyWith(void Function(AtRecord) updates) => super.copyWith((message) => updates(message as AtRecord)) as AtRecord;
  @override
  BuilderInfo get info_ => _i;
  @override
  AtRecord createEmptyInstance() => create();
  static AtRecord create() => AtRecord._();
  static PbList<AtRecord> createRepeated() => PbList<AtRecord>();
  static AtRecord? _defaultInstance;
  static AtRecord getDefault() => _defaultInstance ??= create()..freeze();

  Int64 get id => getField(1) as Int64;
  set id(Int64 v) => setField(1, v);
  bool hasId() => hasField(1);
  void clearId() => clearField(1);
  /// 被@的 ID,感觉没啥用
  String get userId => getField(2) as String;
  set userId(String v) => setField(2, v);
  bool hasUserId() => hasField(2);
  void clearUserId() => clearField(2);
  /// 被@的名称,感觉也没啥用
  String get nickname => getField(3) as String;
  set nickname(String v) => setField(3, v);
  bool hasNickname() => hasField(3);
  void clearNickname() => clearField(3);
  /// @消息所属的对话 ID(例如群 ID),感觉还没啥用
  String get chatId => getField(4) as String;
  set chatId(String v) => setField(4, v);
  bool hasChatId() => hasField(4);
  void clearChatId() => clearField(4);
  String get messageContent => getField(5) as String;
  set messageContent(String v) => setField(5, v);
  bool hasMessageContent() => hasField(5);
  void clearMessageContent() => clearField(5);
  /// 发起@的对象 ID
  String get sourceId => getField(6) as String;
  set sourceId(String v) => setField(6, v);
  bool hasSourceId() => hasField(6);
  void clearSourceId() => clearField(6);
  /// 发起@对象的名称
  String get sourceNickname => getField(7) as String;
  set sourceNickname(String v) => setField(7, v);
  bool hasSourceNickname() => hasField(7);
  void clearSourceNickname() => clearField(7);
  /// 发起@的消息序列
  Int64 get sequence => getField(8) as Int64;
  set sequence(Int64 v) => setField(8, v);
  bool hasSequence() => hasField(8);
  void clearSequence() => clearField(8);
}

class ConversationListResponseConversationItem extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('ConversationListResponseConversationItem', createEmptyInstance: create)
    ..aOS(1, 'chatId', protoName: 'chat_id')
    ..a<ChatType>(2, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOS(3, 'conversationName', protoName: 'conversation_name')
    ..aOS(4, 'conversationContent', protoName: 'conversation_content')
    ..aInt64(5, 'sort', protoName: 'sort')
    ..aInt64(6, 'unreadCount', protoName: 'unread_count')
    ..aInt64(7, 'isAt', protoName: 'is_at')
    ..aInt64(8, 'avatarId', protoName: 'avatar_id')
    ..aOS(9, 'avatarUrl', protoName: 'avatar_url')
    ..aInt64(10, 'updateTime', protoName: 'update_time')
    ..aInt64(11, 'noNotify', protoName: 'no_notify')
    ..aInt64(12, 'msgTime', protoName: 'msg_time')
    ..aInt64(13, 'isVip', protoName: 'is_vip')
    ..pc<AtRecord>(14, 'atRecords', PbFieldType.PM, subBuilder: AtRecord.create, protoName: 'at_records')
    ..aOS(15, 'chatName', protoName: 'chat_name')
    ..aInt64(16, 'certificationLevel', protoName: 'certification_level')
    ..hasRequiredFields = false;

  ConversationListResponseConversationItem._() : super();
  factory ConversationListResponseConversationItem() => ConversationListResponseConversationItem._();
  factory ConversationListResponseConversationItem.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ConversationListResponseConversationItem.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  ConversationListResponseConversationItem clone() => ConversationListResponseConversationItem()..mergeFromMessage(this);
  @override
  ConversationListResponseConversationItem copyWith(void Function(ConversationListResponseConversationItem) updates) => super.copyWith((message) => updates(message as ConversationListResponseConversationItem)) as ConversationListResponseConversationItem;
  @override
  BuilderInfo get info_ => _i;
  @override
  ConversationListResponseConversationItem createEmptyInstance() => create();
  static ConversationListResponseConversationItem create() => ConversationListResponseConversationItem._();
  static PbList<ConversationListResponseConversationItem> createRepeated() => PbList<ConversationListResponseConversationItem>();
  static ConversationListResponseConversationItem? _defaultInstance;
  static ConversationListResponseConversationItem getDefault() => _defaultInstance ??= create()..freeze();

  /// 对象 ID
  String get chatId => getField(1) as String;
  set chatId(String v) => setField(1, v);
  bool hasChatId() => hasField(1);
  void clearChatId() => clearField(1);
  /// 对象类型
  ChatType get chatType => getField(2) as ChatType;
  set chatType(ChatType v) => setField(2, v);
  bool hasChatType() => hasField(2);
  void clearChatType() => clearField(2);
  /// 备注名称
  String get conversationName => getField(3) as String;
  set conversationName(String v) => setField(3, v);
  bool hasConversationName() => hasField(3);
  void clearConversationName() => clearField(3);
  /// 消息内容
  String get conversationContent => getField(4) as String;
  set conversationContent(String v) => setField(4, v);
  bool hasConversationContent() => hasField(4);
  void clearConversationContent() => clearField(4);
  /// 加入对话列表时间戳(毫秒)
  Int64 get sort => getField(5) as Int64;
  set sort(Int64 v) => setField(5, v);
  bool hasSort() => hasField(5);
  void clearSort() => clearField(5);
  /// 未读消息数
  Int64 get unreadCount => getField(6) as Int64;
  set unreadCount(Int64 v) => setField(6, v);
  bool hasUnreadCount() => hasField(6);
  void clearUnreadCount() => clearField(6);
  /// 是否被@
  Int64 get isAt => getField(7) as Int64;
  set isAt(Int64 v) => setField(7, v);
  bool hasIsAt() => hasField(7);
  void clearIsAt() => clearField(7);
  /// 头像 ID
  Int64 get avatarId => getField(8) as Int64;
  set avatarId(Int64 v) => setField(8, v);
  bool hasAvatarId() => hasField(8);
  void clearAvatarId() => clearField(8);
  /// 头像 URL
  String get avatarUrl => getField(9) as String;
  set avatarUrl(String v) => setField(9, v);
  bool hasAvatarUrl() => hasField(9);
  void clearAvatarUrl() => clearField(9);
  Int64 get updateTime => getField(10) as Int64;
  set updateTime(Int64 v) => setField(10, v);
  bool hasUpdateTime() => hasField(10);
  void clearUpdateTime() => clearField(10);
  /// 免打扰
  Int64 get noNotify => getField(11) as Int64;
  set noNotify(Int64 v) => setField(11, v);
  bool hasNoNotify() => hasField(11);
  void clearNoNotify() => clearField(11);
  /// 消息发送时间戳(秒)
  Int64 get msgTime => getField(12) as Int64;
  set msgTime(Int64 v) => setField(12, v);
  bool hasMsgTime() => hasField(12);
  void clearMsgTime() => clearField(12);
  /// 是否为 VIP
  Int64 get isVip => getField(13) as Int64;
  set isVip(Int64 v) => setField(13, v);
  bool hasIsVip() => hasField(13);
  void clearIsVip() => clearField(13);
  /// @数据
  List<AtRecord> get atRecords => getField(14) as List<AtRecord>;
  /// 用户真实名称
  String get chatName => getField(15) as String;
  set chatName(String v) => setField(15, v);
  bool hasChatName() => hasField(15);
  void clearChatName() => clearField(15);
  /// 认证,1-官方, 2-地区
  Int64 get certificationLevel => getField(16) as Int64;
  set certificationLevel(Int64 v) => setField(16, v);
  bool hasCertificationLevel() => hasField(16);
  void clearCertificationLevel() => clearField(16);
}

/// 列出对话
class ConversationListResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('ConversationListResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..pc<ConversationListResponseConversationItem>(2, 'conversations', PbFieldType.PM, subBuilder: ConversationListResponseConversationItem.create, protoName: 'conversations')
    ..aInt64(3, 'conversationsTotal', protoName: 'conversations_total')
    ..aOS(4, 'hash', protoName: 'hash')
    ..hasRequiredFields = false;

  ConversationListResponse._() : super();
  factory ConversationListResponse() => ConversationListResponse._();
  factory ConversationListResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ConversationListResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  ConversationListResponse clone() => ConversationListResponse()..mergeFromMessage(this);
  @override
  ConversationListResponse copyWith(void Function(ConversationListResponse) updates) => super.copyWith((message) => updates(message as ConversationListResponse)) as ConversationListResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  ConversationListResponse createEmptyInstance() => create();
  static ConversationListResponse create() => ConversationListResponse._();
  static PbList<ConversationListResponse> createRepeated() => PbList<ConversationListResponse>();
  static ConversationListResponse? _defaultInstance;
  static ConversationListResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  List<ConversationListResponseConversationItem> get conversations => getField(2) as List<ConversationListResponseConversationItem>;
  /// 列表中对话的数量
  Int64 get conversationsTotal => getField(3) as Int64;
  set conversationsTotal(Int64 v) => setField(3, v);
  bool hasConversationsTotal() => hasField(3);
  void clearConversationsTotal() => clearField(3);
  /// 对话列表的 md5
  String get hash => getField(4) as String;
  set hash(String v) => setField(4, v);
  bool hasHash() => hasField(4);
  void clearHash() => clearField(4);
}
