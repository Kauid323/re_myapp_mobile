// lib/proto/friend.pb.dart -- Friend 相关 messages from full.proto
// Hand-written to be semantically equivalent to full.proto, using package:protobuf's
// GeneratedMessage API directly (protoc is not available in this environment).
// Field-level /// comments are carried over verbatim from the matching `//` comment
// in full.proto so the original field semantics stay documented.

import 'package:protobuf/protobuf.dart';
import 'package:fixnum/fixnum.dart';

import 'common/common.pb.dart';
import 'common/common.pbenum.dart';

class AddressBookRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('AddressBookRequest', createEmptyInstance: create)
    ..aOM<RequestHeader>(1, 'header', subBuilder: RequestHeader.create, protoName: 'header')
    ..aOS(2, 'hash', protoName: 'hash')
    ..hasRequiredFields = false;

  AddressBookRequest._() : super();
  factory AddressBookRequest() => AddressBookRequest._();
  factory AddressBookRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory AddressBookRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  AddressBookRequest clone() => AddressBookRequest()..mergeFromMessage(this);
  @override
  AddressBookRequest copyWith(void Function(AddressBookRequest) updates) => super.copyWith((message) => updates(message as AddressBookRequest)) as AddressBookRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  AddressBookRequest createEmptyInstance() => create();
  static AddressBookRequest create() => AddressBookRequest._();
  static PbList<AddressBookRequest> createRepeated() => PbList<AddressBookRequest>();
  static AddressBookRequest? _defaultInstance;
  static AddressBookRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestHeader get header => getField(1) as RequestHeader;
  set header(RequestHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 上一次通讯录的 MD5,如果和服务端一致则返回空列表
  String get hash => getField(2) as String;
  set hash(String v) => setField(2, v);
  bool hasHash() => hasField(2);
  void clearHash() => clearField(2);
}

/// 聊天对象数据
class AddressBookInfo extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('AddressBookInfo', createEmptyInstance: create)
    ..aOS(1, 'id', protoName: 'id')
    ..aOS(2, 'name', protoName: 'name')
    ..aOS(3, 'avatarUrl', protoName: 'avatar_url')
    ..aInt64(4, 'isMine', protoName: 'is_mine')
    ..aInt64(5, 'noNotify', protoName: 'no_notify')
    ..aInt64(6, 'typ', protoName: 'typ')
    ..aInt64(7, 'isVip', protoName: 'is_vip')
    ..aOS(8, 'nickname', protoName: 'nickname')
    ..hasRequiredFields = false;

  AddressBookInfo._() : super();
  factory AddressBookInfo() => AddressBookInfo._();
  factory AddressBookInfo.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory AddressBookInfo.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  AddressBookInfo clone() => AddressBookInfo()..mergeFromMessage(this);
  @override
  AddressBookInfo copyWith(void Function(AddressBookInfo) updates) => super.copyWith((message) => updates(message as AddressBookInfo)) as AddressBookInfo;
  @override
  BuilderInfo get info_ => _i;
  @override
  AddressBookInfo createEmptyInstance() => create();
  static AddressBookInfo create() => AddressBookInfo._();
  static PbList<AddressBookInfo> createRepeated() => PbList<AddressBookInfo>();
  static AddressBookInfo? _defaultInstance;
  static AddressBookInfo getDefault() => _defaultInstance ??= create()..freeze();

  /// 聊天对象 ID
  String get id => getField(1) as String;
  set id(String v) => setField(1, v);
  bool hasId() => hasField(1);
  void clearId() => clearField(1);
  /// 聊天对象备注名称
  String get name => getField(2) as String;
  set name(String v) => setField(2, v);
  bool hasName() => hasField(2);
  void clearName() => clearField(2);
  /// 聊天对象头像 url
  String get avatarUrl => getField(3) as String;
  set avatarUrl(String v) => setField(3, v);
  bool hasAvatarUrl() => hasField(3);
  void clearAvatarUrl() => clearField(3);
  /// 群权限等级(普通用户无此项(数值为 0 或无此项),群主 100,管理员 2),只有群列表才有此项
  Int64 get isMine => getField(4) as Int64;
  set isMine(Int64 v) => setField(4, v);
  bool hasIsMine() => hasField(4);
  void clearIsMine() => clearField(4);
  /// 免打扰
  Int64 get noNotify => getField(5) as Int64;
  set noNotify(Int64 v) => setField(5, v);
  bool hasNoNotify() => hasField(5);
  void clearNoNotify() => clearField(5);
  /// typ = 1 时该机器人将不会出现在群聊邀请候选中
  Int64 get typ => getField(6) as Int64;
  set typ(Int64 v) => setField(6, v);
  bool hasTyp() => hasField(6);
  void clearTyp() => clearField(6);
  Int64 get isVip => getField(7) as Int64;
  set isVip(Int64 v) => setField(7, v);
  bool hasIsVip() => hasField(7);
  void clearIsVip() => clearField(7);
  /// 聊天对象真实名称
  String get nickname => getField(8) as String;
  set nickname(String v) => setField(8, v);
  bool hasNickname() => hasField(8);
  void clearNickname() => clearField(8);
}

/// 列表数据
class AddressBookItem extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('AddressBookItem', createEmptyInstance: create)
    ..aOS(1, 'title', protoName: 'title')
    ..pc<AddressBookInfo>(2, 'list', PbFieldType.PM, subBuilder: AddressBookInfo.create, protoName: 'list')
    ..a<ChatType>(3, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..hasRequiredFields = false;

  AddressBookItem._() : super();
  factory AddressBookItem() => AddressBookItem._();
  factory AddressBookItem.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory AddressBookItem.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  AddressBookItem clone() => AddressBookItem()..mergeFromMessage(this);
  @override
  AddressBookItem copyWith(void Function(AddressBookItem) updates) => super.copyWith((message) => updates(message as AddressBookItem)) as AddressBookItem;
  @override
  BuilderInfo get info_ => _i;
  @override
  AddressBookItem createEmptyInstance() => create();
  static AddressBookItem create() => AddressBookItem._();
  static PbList<AddressBookItem> createRepeated() => PbList<AddressBookItem>();
  static AddressBookItem? _defaultInstance;
  static AddressBookItem getDefault() => _defaultInstance ??= create()..freeze();

  /// 聊天对象列表名称，为“用户”，“我加入的群聊”，“机器人”
  String get title => getField(1) as String;
  set title(String v) => setField(1, v);
  bool hasTitle() => hasField(1);
  void clearTitle() => clearField(1);
  List<AddressBookInfo> get list => getField(2) as List<AddressBookInfo>;
  ChatType get chatType => getField(3) as ChatType;
  set chatType(ChatType v) => setField(3, v);
  bool hasChatType() => hasField(3);
  void clearChatType() => clearField(3);
}

/// 聊天对话列表
class AddressBookResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('AddressBookResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..pc<AddressBookItem>(2, 'list', PbFieldType.PM, subBuilder: AddressBookItem.create, protoName: 'list')
    ..aOS(3, 'hash', protoName: 'hash')
    ..hasRequiredFields = false;

  AddressBookResponse._() : super();
  factory AddressBookResponse() => AddressBookResponse._();
  factory AddressBookResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory AddressBookResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  AddressBookResponse clone() => AddressBookResponse()..mergeFromMessage(this);
  @override
  AddressBookResponse copyWith(void Function(AddressBookResponse) updates) => super.copyWith((message) => updates(message as AddressBookResponse)) as AddressBookResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  AddressBookResponse createEmptyInstance() => create();
  static AddressBookResponse create() => AddressBookResponse._();
  static PbList<AddressBookResponse> createRepeated() => PbList<AddressBookResponse>();
  static AddressBookResponse? _defaultInstance;
  static AddressBookResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  List<AddressBookItem> get list => getField(2) as List<AddressBookItem>;
  String get hash => getField(3) as String;
  set hash(String v) => setField(3, v);
  bool hasHash() => hasField(3);
  void clearHash() => clearField(3);
}

/// 申请/邀请列表
class FriendRequestListRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('FriendRequestListRequest', createEmptyInstance: create)
    ..aOM<RequestPagination>(1, 'pagination', subBuilder: RequestPagination.create, protoName: 'pagination')
    ..hasRequiredFields = false;

  FriendRequestListRequest._() : super();
  factory FriendRequestListRequest() => FriendRequestListRequest._();
  factory FriendRequestListRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory FriendRequestListRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  FriendRequestListRequest clone() => FriendRequestListRequest()..mergeFromMessage(this);
  @override
  FriendRequestListRequest copyWith(void Function(FriendRequestListRequest) updates) => super.copyWith((message) => updates(message as FriendRequestListRequest)) as FriendRequestListRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  FriendRequestListRequest createEmptyInstance() => create();
  static FriendRequestListRequest create() => FriendRequestListRequest._();
  static PbList<FriendRequestListRequest> createRepeated() => PbList<FriendRequestListRequest>();
  static FriendRequestListRequest? _defaultInstance;
  static FriendRequestListRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestPagination get pagination => getField(1) as RequestPagination;
  set pagination(RequestPagination v) => setField(1, v);
  bool hasPagination() => hasField(1);
  void clearPagination() => clearField(1);
}

class FriendRequestItem extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('FriendRequestItem', createEmptyInstance: create)
    ..aOS(1, 'recvNickname', protoName: 'recv_nickname')
    ..aOS(2, 'recvAvatarUrl', protoName: 'recv_avatar_url')
    ..aOS(3, 'senderNickname', protoName: 'sender_nickname')
    ..aOS(4, 'senderAvatarUrl', protoName: 'sender_avatar_url')
    ..aOS(5, 'groupName', protoName: 'group_name')
    ..aOS(6, 'groupAvatarUrl', protoName: 'group_avatar_url')
    ..aOS(7, 'senderId', protoName: 'sender_id')
    ..aOS(8, 'userId', protoName: 'user_id')
    ..a<ChatType>(9, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aInt64(10, 'typ', protoName: 'typ')
    ..aOS(11, 'chatId', protoName: 'chat_id')
    ..aOS(12, 'recvId', protoName: 'recv_id')
    ..aInt64(13, 'agree', protoName: 'agree')
    ..aInt64(14, 'agreeTime', protoName: 'agree_time')
    ..aOS(15, 'agreeReason', protoName: 'agree_reason')
    ..aInt64(16, 'createTime', protoName: 'create_time')
    ..aOS(17, 'createTimeText', protoName: 'create_time_text')
    ..aInt64(18, 'requestId', protoName: 'request_id')
    ..aOS(19, 'botName', protoName: 'bot_name')
    ..aOS(20, 'botAvatarUrl', protoName: 'bot_avatar_url')
    ..aInt64(21, 'ignore', protoName: 'ignore')
    ..aOS(22, 'operatorNickname', protoName: 'operator_nickname')
    ..aOS(23, 'remark', protoName: 'remark')
    ..aInt64(24, 'isVip', protoName: 'is_vip')
    ..hasRequiredFields = false;

  FriendRequestItem._() : super();
  factory FriendRequestItem() => FriendRequestItem._();
  factory FriendRequestItem.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory FriendRequestItem.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  FriendRequestItem clone() => FriendRequestItem()..mergeFromMessage(this);
  @override
  FriendRequestItem copyWith(void Function(FriendRequestItem) updates) => super.copyWith((message) => updates(message as FriendRequestItem)) as FriendRequestItem;
  @override
  BuilderInfo get info_ => _i;
  @override
  FriendRequestItem createEmptyInstance() => create();
  static FriendRequestItem create() => FriendRequestItem._();
  static PbList<FriendRequestItem> createRepeated() => PbList<FriendRequestItem>();
  static FriendRequestItem? _defaultInstance;
  static FriendRequestItem getDefault() => _defaultInstance ??= create()..freeze();

  /// 接收者名称
  String get recvNickname => getField(1) as String;
  set recvNickname(String v) => setField(1, v);
  bool hasRecvNickname() => hasField(1);
  void clearRecvNickname() => clearField(1);
  /// 接收者头像
  String get recvAvatarUrl => getField(2) as String;
  set recvAvatarUrl(String v) => setField(2, v);
  bool hasRecvAvatarUrl() => hasField(2);
  void clearRecvAvatarUrl() => clearField(2);
  /// 请求方名称
  String get senderNickname => getField(3) as String;
  set senderNickname(String v) => setField(3, v);
  bool hasSenderNickname() => hasField(3);
  void clearSenderNickname() => clearField(3);
  /// 请求方头像
  String get senderAvatarUrl => getField(4) as String;
  set senderAvatarUrl(String v) => setField(4, v);
  bool hasSenderAvatarUrl() => hasField(4);
  void clearSenderAvatarUrl() => clearField(4);
  /// 群组名称
  String get groupName => getField(5) as String;
  set groupName(String v) => setField(5, v);
  bool hasGroupName() => hasField(5);
  void clearGroupName() => clearField(5);
  /// 群组头像
  String get groupAvatarUrl => getField(6) as String;
  set groupAvatarUrl(String v) => setField(6, v);
  bool hasGroupAvatarUrl() => hasField(6);
  void clearGroupAvatarUrl() => clearField(6);
  /// 邀请者 ID (字段8同此含义)
  String get senderId => getField(7) as String;
  set senderId(String v) => setField(7, v);
  bool hasSenderId() => hasField(7);
  void clearSenderId() => clearField(7);
  String get userId => getField(8) as String;
  set userId(String v) => setField(8, v);
  bool hasUserId() => hasField(8);
  void clearUserId() => clearField(8);
  /// 来源类型
  ChatType get chatType => getField(9) as ChatType;
  set chatType(ChatType v) => setField(9, v);
  bool hasChatType() => hasField(9);
  void clearChatType() => clearField(9);
  /// 目标类型
  Int64 get typ => getField(10) as Int64;
  set typ(Int64 v) => setField(10, v);
  bool hasTyp() => hasField(10);
  void clearTyp() => clearField(10);
  /// 目标 ID
  String get chatId => getField(11) as String;
  set chatId(String v) => setField(11, v);
  bool hasChatId() => hasField(11);
  void clearChatId() => clearField(11);
  /// 接收者 ID
  String get recvId => getField(12) as String;
  set recvId(String v) => setField(12, v);
  bool hasRecvId() => hasField(12);
  void clearRecvId() => clearField(12);
  /// 处理结果
  Int64 get agree => getField(13) as Int64;
  set agree(Int64 v) => setField(13, v);
  bool hasAgree() => hasField(13);
  void clearAgree() => clearField(13);
  /// 处理时间戳
  Int64 get agreeTime => getField(14) as Int64;
  set agreeTime(Int64 v) => setField(14, v);
  bool hasAgreeTime() => hasField(14);
  void clearAgreeTime() => clearField(14);
  String get agreeReason => getField(15) as String;
  set agreeReason(String v) => setField(15, v);
  bool hasAgreeReason() => hasField(15);
  void clearAgreeReason() => clearField(15);
  /// 邀请时间戳
  Int64 get createTime => getField(16) as Int64;
  set createTime(Int64 v) => setField(16, v);
  bool hasCreateTime() => hasField(16);
  void clearCreateTime() => clearField(16);
  /// 邀请时间字符串
  String get createTimeText => getField(17) as String;
  set createTimeText(String v) => setField(17, v);
  bool hasCreateTimeText() => hasField(17);
  void clearCreateTimeText() => clearField(17);
  /// 请求 ID
  Int64 get requestId => getField(18) as Int64;
  set requestId(Int64 v) => setField(18, v);
  bool hasRequestId() => hasField(18);
  void clearRequestId() => clearField(18);
  /// 机器人名称
  String get botName => getField(19) as String;
  set botName(String v) => setField(19, v);
  bool hasBotName() => hasField(19);
  void clearBotName() => clearField(19);
  /// 机器人头像
  String get botAvatarUrl => getField(20) as String;
  set botAvatarUrl(String v) => setField(20, v);
  bool hasBotAvatarUrl() => hasField(20);
  void clearBotAvatarUrl() => clearField(20);
  /// agree == 0 和 ignore == 1 时将忽略（不显示）
  Int64 get ignore => getField(21) as Int64;
  set ignore(Int64 v) => setField(21, v);
  bool hasIgnore() => hasField(21);
  void clearIgnore() => clearField(21);
  /// 处理者名称
  String get operatorNickname => getField(22) as String;
  set operatorNickname(String v) => setField(22, v);
  bool hasOperatorNickname() => hasField(22);
  void clearOperatorNickname() => clearField(22);
  /// 备注信息
  String get remark => getField(23) as String;
  set remark(String v) => setField(23, v);
  bool hasRemark() => hasField(23);
  void clearRemark() => clearField(23);
  /// 是否为 VIP
  Int64 get isVip => getField(24) as Int64;
  set isVip(Int64 v) => setField(24, v);
  bool hasIsVip() => hasField(24);
  void clearIsVip() => clearField(24);
}

class FriendRequestListResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('FriendRequestListResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..pc<FriendRequestItem>(2, 'friendRequests', PbFieldType.PM, subBuilder: FriendRequestItem.create, protoName: 'friend_requests')
    ..aInt64(3, 'total', protoName: 'total')
    ..aInt64(4, 'nothandleTotal', protoName: 'nothandle_total')
    ..hasRequiredFields = false;

  FriendRequestListResponse._() : super();
  factory FriendRequestListResponse() => FriendRequestListResponse._();
  factory FriendRequestListResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory FriendRequestListResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  FriendRequestListResponse clone() => FriendRequestListResponse()..mergeFromMessage(this);
  @override
  FriendRequestListResponse copyWith(void Function(FriendRequestListResponse) updates) => super.copyWith((message) => updates(message as FriendRequestListResponse)) as FriendRequestListResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  FriendRequestListResponse createEmptyInstance() => create();
  static FriendRequestListResponse create() => FriendRequestListResponse._();
  static PbList<FriendRequestListResponse> createRepeated() => PbList<FriendRequestListResponse>();
  static FriendRequestListResponse? _defaultInstance;
  static FriendRequestListResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 请求列表
  List<FriendRequestItem> get friendRequests => getField(2) as List<FriendRequestItem>;
  /// 总请求数
  Int64 get total => getField(3) as Int64;
  set total(Int64 v) => setField(3, v);
  bool hasTotal() => hasField(3);
  void clearTotal() => clearField(3);
  /// 待处理请求数
  Int64 get nothandleTotal => getField(4) as Int64;
  set nothandleTotal(Int64 v) => setField(4, v);
  bool hasNothandleTotal() => hasField(4);
  void clearNothandleTotal() => clearField(4);
}

/// TagMemberRequest 的嵌套 Data 消息
class TagMemberRequest_Data extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('TagMemberRequest_Data', createEmptyInstance: create)
    ..a<int>(1, 'size', PbFieldType.O3, protoName: 'size')
    ..a<int>(2, 'page', PbFieldType.O3, protoName: 'page')
    ..hasRequiredFields = false;

  TagMemberRequest_Data._() : super();
  factory TagMemberRequest_Data() => TagMemberRequest_Data._();
  factory TagMemberRequest_Data.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory TagMemberRequest_Data.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  TagMemberRequest_Data clone() => TagMemberRequest_Data()..mergeFromMessage(this);
  @override
  TagMemberRequest_Data copyWith(void Function(TagMemberRequest_Data) updates) => super.copyWith((message) => updates(message as TagMemberRequest_Data)) as TagMemberRequest_Data;
  @override
  BuilderInfo get info_ => _i;
  @override
  TagMemberRequest_Data createEmptyInstance() => create();
  static TagMemberRequest_Data create() => TagMemberRequest_Data._();
  static PbList<TagMemberRequest_Data> createRepeated() => PbList<TagMemberRequest_Data>();
  static TagMemberRequest_Data? _defaultInstance;
  static TagMemberRequest_Data getDefault() => _defaultInstance ??= create()..freeze();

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

/// group-tag
class TagMemberRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('TagMemberRequest', createEmptyInstance: create)
    ..aOM<TagMemberRequest_Data>(2, 'data', subBuilder: TagMemberRequest_Data.create, protoName: 'data')
    ..aOS(3, 'groupId', protoName: 'group_id')
    ..aInt64(4, 'tagId', protoName: 'tag_id')
    ..hasRequiredFields = false;

  TagMemberRequest._() : super();
  factory TagMemberRequest() => TagMemberRequest._();
  factory TagMemberRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory TagMemberRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  TagMemberRequest clone() => TagMemberRequest()..mergeFromMessage(this);
  @override
  TagMemberRequest copyWith(void Function(TagMemberRequest) updates) => super.copyWith((message) => updates(message as TagMemberRequest)) as TagMemberRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  TagMemberRequest createEmptyInstance() => create();
  static TagMemberRequest create() => TagMemberRequest._();
  static PbList<TagMemberRequest> createRepeated() => PbList<TagMemberRequest>();
  static TagMemberRequest? _defaultInstance;
  static TagMemberRequest getDefault() => _defaultInstance ??= create()..freeze();

  TagMemberRequest_Data get data => getField(2) as TagMemberRequest_Data;
  set data(TagMemberRequest_Data v) => setField(2, v);
  bool hasData() => hasField(2);
  void clearData() => clearField(2);
  /// 标签所处群聊 ID
  String get groupId => getField(3) as String;
  set groupId(String v) => setField(3, v);
  bool hasGroupId() => hasField(3);
  void clearGroupId() => clearField(3);
  /// 标签 ID
  Int64 get tagId => getField(4) as Int64;
  set tagId(Int64 v) => setField(4, v);
  bool hasTagId() => hasField(4);
  void clearTagId() => clearField(4);
}

/// 获取群口令关联群聊
class InfoAddFriendRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('InfoAddFriendRequest', createEmptyInstance: create)
    ..aOS(2, 'keyword', protoName: 'keyword')
    ..hasRequiredFields = false;

  InfoAddFriendRequest._() : super();
  factory InfoAddFriendRequest() => InfoAddFriendRequest._();
  factory InfoAddFriendRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory InfoAddFriendRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  InfoAddFriendRequest clone() => InfoAddFriendRequest()..mergeFromMessage(this);
  @override
  InfoAddFriendRequest copyWith(void Function(InfoAddFriendRequest) updates) => super.copyWith((message) => updates(message as InfoAddFriendRequest)) as InfoAddFriendRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  InfoAddFriendRequest createEmptyInstance() => create();
  static InfoAddFriendRequest create() => InfoAddFriendRequest._();
  static PbList<InfoAddFriendRequest> createRepeated() => PbList<InfoAddFriendRequest>();
  static InfoAddFriendRequest? _defaultInstance;
  static InfoAddFriendRequest getDefault() => _defaultInstance ??= create()..freeze();

  /// 欲要搜索的群口令
  String get keyword => getField(2) as String;
  set keyword(String v) => setField(2, v);
  bool hasKeyword() => hasField(2);
  void clearKeyword() => clearField(2);
}

class InfoAddFriendResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('InfoAddFriendResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..aOM<Group>(2, 'data', subBuilder: Group.create, protoName: 'data')
    ..hasRequiredFields = false;

  InfoAddFriendResponse._() : super();
  factory InfoAddFriendResponse() => InfoAddFriendResponse._();
  factory InfoAddFriendResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory InfoAddFriendResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  InfoAddFriendResponse clone() => InfoAddFriendResponse()..mergeFromMessage(this);
  @override
  InfoAddFriendResponse copyWith(void Function(InfoAddFriendResponse) updates) => super.copyWith((message) => updates(message as InfoAddFriendResponse)) as InfoAddFriendResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  InfoAddFriendResponse createEmptyInstance() => create();
  static InfoAddFriendResponse create() => InfoAddFriendResponse._();
  static PbList<InfoAddFriendResponse> createRepeated() => PbList<InfoAddFriendResponse>();
  static InfoAddFriendResponse? _defaultInstance;
  static InfoAddFriendResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  Group get data => getField(2) as Group;
  set data(Group v) => setField(2, v);
  bool hasData() => hasField(2);
  void clearData() => clearField(2);
}
