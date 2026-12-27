// lib/proto/bot.pb.dart -- Bot 相关 messages from full.proto
// Hand-written to be semantically equivalent to full.proto, using package:protobuf's
// GeneratedMessage API directly (protoc is not available in this environment).
// Field-level /// comments are carried over verbatim from the matching `//` comment
// in full.proto so the original field semantics stay documented.

import 'package:protobuf/protobuf.dart';
import 'package:fixnum/fixnum.dart';

import 'common/common.pb.dart';
import 'common/common.pbenum.dart';
import 'instruction.pb.dart';

class BotInfoRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('BotInfoRequest', createEmptyInstance: create)
    ..aOS(2, 'id', protoName: 'id')
    ..hasRequiredFields = false;

  BotInfoRequest._() : super();
  factory BotInfoRequest() => BotInfoRequest._();
  factory BotInfoRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory BotInfoRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  BotInfoRequest clone() => BotInfoRequest()..mergeFromMessage(this);
  @override
  BotInfoRequest copyWith(void Function(BotInfoRequest) updates) => super.copyWith((message) => updates(message as BotInfoRequest)) as BotInfoRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  BotInfoRequest createEmptyInstance() => create();
  static BotInfoRequest create() => BotInfoRequest._();
  static PbList<BotInfoRequest> createRepeated() => PbList<BotInfoRequest>();
  static BotInfoRequest? _defaultInstance;
  static BotInfoRequest getDefault() => _defaultInstance ??= create()..freeze();

  /// 机器人 ID
  String get id => getField(2) as String;
  set id(String v) => setField(2, v);
  bool hasId() => hasField(2);
  void clearId() => clearField(2);
}

/// 停用/恢复机器人请求（1.0.12+13 新增，full.proto 未收录）。
class BotStopRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('BotStopRequest', createEmptyInstance: create)
    ..aOM<RequestHeader>(1, 'header', subBuilder: RequestHeader.create, protoName: 'header')
    ..aOS(2, 'botId', protoName: 'botId')
    ..aInt64(3, 'isStop', protoName: 'isStop')
    ..hasRequiredFields = false;

  BotStopRequest._() : super();
  factory BotStopRequest() => BotStopRequest._();
  factory BotStopRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory BotStopRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  BotStopRequest clone() => BotStopRequest()..mergeFromMessage(this);
  @override
  BotStopRequest copyWith(void Function(BotStopRequest) updates) => super.copyWith((message) => updates(message as BotStopRequest)) as BotStopRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  BotStopRequest createEmptyInstance() => create();
  static BotStopRequest create() => BotStopRequest._();
  static PbList<BotStopRequest> createRepeated() => PbList<BotStopRequest>();
  static BotStopRequest? _defaultInstance;
  static BotStopRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestHeader get header => getField(1) as RequestHeader;
  set header(RequestHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  String get botId => getField(2) as String;
  set botId(String v) => setField(2, v);
  bool hasBotId() => hasField(2);
  void clearBotId() => clearField(2);
  Int64 get isStop => getField(3) as Int64;
  set isStop(Int64 v) => setField(3, v);
  bool hasIsStop() => hasField(3);
  void clearIsStop() => clearField(3);
}

/// 获取机器人信息返回信息
class BotInfoResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('BotInfoResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..aOM<Bot>(2, 'data', subBuilder: Bot.create, protoName: 'data')
    ..hasRequiredFields = false;

  BotInfoResponse._() : super();
  factory BotInfoResponse() => BotInfoResponse._();
  factory BotInfoResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory BotInfoResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  BotInfoResponse clone() => BotInfoResponse()..mergeFromMessage(this);
  @override
  BotInfoResponse copyWith(void Function(BotInfoResponse) updates) => super.copyWith((message) => updates(message as BotInfoResponse)) as BotInfoResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  BotInfoResponse createEmptyInstance() => create();
  static BotInfoResponse create() => BotInfoResponse._();
  static PbList<BotInfoResponse> createRepeated() => PbList<BotInfoResponse>();
  static BotInfoResponse? _defaultInstance;
  static BotInfoResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  Bot get data => getField(2) as Bot;
  set data(Bot v) => setField(2, v);
  bool hasData() => hasField(2);
  void clearData() => clearField(2);
}

/// 看板
class BoardRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('BoardRequest', createEmptyInstance: create)
    ..aOS(3, 'id', protoName: 'id')
    ..a<ChatType>(4, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..hasRequiredFields = false;

  BoardRequest._() : super();
  factory BoardRequest() => BoardRequest._();
  factory BoardRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory BoardRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  BoardRequest clone() => BoardRequest()..mergeFromMessage(this);
  @override
  BoardRequest copyWith(void Function(BoardRequest) updates) => super.copyWith((message) => updates(message as BoardRequest)) as BoardRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  BoardRequest createEmptyInstance() => create();
  static BoardRequest create() => BoardRequest._();
  static PbList<BoardRequest> createRepeated() => PbList<BoardRequest>();
  static BoardRequest? _defaultInstance;
  static BoardRequest getDefault() => _defaultInstance ??= create()..freeze();

  /// 对象 ID
  String get id => getField(3) as String;
  set id(String v) => setField(3, v);
  bool hasId() => hasField(3);
  void clearId() => clearField(3);
  /// 对象类型
  ChatType get chatType => getField(4) as ChatType;
  set chatType(ChatType v) => setField(4, v);
  bool hasChatType() => hasField(4);
  void clearChatType() => clearField(4);
}

/// 获取看板返回
class BoardResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('BoardResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..aOM<BotBoardMessage>(2, 'data', subBuilder: BotBoardMessage.create, protoName: 'data')
    ..hasRequiredFields = false;

  BoardResponse._() : super();
  factory BoardResponse() => BoardResponse._();
  factory BoardResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory BoardResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  BoardResponse clone() => BoardResponse()..mergeFromMessage(this);
  @override
  BoardResponse copyWith(void Function(BoardResponse) updates) => super.copyWith((message) => updates(message as BoardResponse)) as BoardResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  BoardResponse createEmptyInstance() => create();
  static BoardResponse create() => BoardResponse._();
  static PbList<BoardResponse> createRepeated() => PbList<BoardResponse>();
  static BoardResponse? _defaultInstance;
  static BoardResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  BotBoardMessage get data => getField(2) as BotBoardMessage;
  set data(BotBoardMessage v) => setField(2, v);
  bool hasData() => hasField(2);
  void clearData() => clearField(2);
}

/// 创建机器人
class CreateBotRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('CreateBotRequest', createEmptyInstance: create)
    ..aOS(2, 'name', protoName: 'name')
    ..aOS(3, 'introduction', protoName: 'introduction')
    ..aOS(4, 'avatarUrl', protoName: 'avatar_url')
    ..aOB(5, 'private', protoName: 'private')
    ..hasRequiredFields = false;

  CreateBotRequest._() : super();
  factory CreateBotRequest() => CreateBotRequest._();
  factory CreateBotRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CreateBotRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  CreateBotRequest clone() => CreateBotRequest()..mergeFromMessage(this);
  @override
  CreateBotRequest copyWith(void Function(CreateBotRequest) updates) => super.copyWith((message) => updates(message as CreateBotRequest)) as CreateBotRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  CreateBotRequest createEmptyInstance() => create();
  static CreateBotRequest create() => CreateBotRequest._();
  static PbList<CreateBotRequest> createRepeated() => PbList<CreateBotRequest>();
  static CreateBotRequest? _defaultInstance;
  static CreateBotRequest getDefault() => _defaultInstance ??= create()..freeze();

  /// 机器人名称
  String get name => getField(2) as String;
  set name(String v) => setField(2, v);
  bool hasName() => hasField(2);
  void clearName() => clearField(2);
  /// 机器人简介
  String get introduction => getField(3) as String;
  set introduction(String v) => setField(3, v);
  bool hasIntroduction() => hasField(3);
  void clearIntroduction() => clearField(3);
  /// 头像 URL
  String get avatarUrl => getField(4) as String;
  set avatarUrl(String v) => setField(4, v);
  bool hasAvatarUrl() => hasField(4);
  void clearAvatarUrl() => clearField(4);
  /// 是否私有(0-公开，1-私有)
  bool get private => getField(5) as bool;
  set private(bool v) => setField(5, v);
  bool hasPrivate() => hasField(5);
  void clearPrivate() => clearField(5);
}

class CreateBotResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('CreateBotResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..aOM<Bot>(2, 'data', subBuilder: Bot.create, protoName: 'data')
    ..hasRequiredFields = false;

  CreateBotResponse._() : super();
  factory CreateBotResponse() => CreateBotResponse._();
  factory CreateBotResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CreateBotResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  CreateBotResponse clone() => CreateBotResponse()..mergeFromMessage(this);
  @override
  CreateBotResponse copyWith(void Function(CreateBotResponse) updates) => super.copyWith((message) => updates(message as CreateBotResponse)) as CreateBotResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  CreateBotResponse createEmptyInstance() => create();
  static CreateBotResponse create() => CreateBotResponse._();
  static PbList<CreateBotResponse> createRepeated() => PbList<CreateBotResponse>();
  static CreateBotResponse? _defaultInstance;
  static CreateBotResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  Bot get data => getField(2) as Bot;
  set data(Bot v) => setField(2, v);
  bool hasData() => hasField(2);
  void clearData() => clearField(2);
}

/// ListFollowerRequest 的嵌套 Data 消息
class ListFollowerRequest_Data extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('ListFollowerRequest_Data', createEmptyInstance: create)
    ..a<int>(1, 'size', PbFieldType.O3, protoName: 'size')
    ..a<int>(2, 'page', PbFieldType.O3, protoName: 'page')
    ..hasRequiredFields = false;

  ListFollowerRequest_Data._() : super();
  factory ListFollowerRequest_Data() => ListFollowerRequest_Data._();
  factory ListFollowerRequest_Data.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListFollowerRequest_Data.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  ListFollowerRequest_Data clone() => ListFollowerRequest_Data()..mergeFromMessage(this);
  @override
  ListFollowerRequest_Data copyWith(void Function(ListFollowerRequest_Data) updates) => super.copyWith((message) => updates(message as ListFollowerRequest_Data)) as ListFollowerRequest_Data;
  @override
  BuilderInfo get info_ => _i;
  @override
  ListFollowerRequest_Data createEmptyInstance() => create();
  static ListFollowerRequest_Data create() => ListFollowerRequest_Data._();
  static PbList<ListFollowerRequest_Data> createRepeated() => PbList<ListFollowerRequest_Data>();
  static ListFollowerRequest_Data? _defaultInstance;
  static ListFollowerRequest_Data getDefault() => _defaultInstance ??= create()..freeze();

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

/// 获取使用者列表
class ListFollowerRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('ListFollowerRequest', createEmptyInstance: create)
    ..aOM<ListFollowerRequest_Data>(2, 'data', subBuilder: ListFollowerRequest_Data.create, protoName: 'data')
    ..aOS(3, 'botId', protoName: 'bot_id')
    ..aOS(4, 'keywords', protoName: 'keywords')
    ..hasRequiredFields = false;

  ListFollowerRequest._() : super();
  factory ListFollowerRequest() => ListFollowerRequest._();
  factory ListFollowerRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListFollowerRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  ListFollowerRequest clone() => ListFollowerRequest()..mergeFromMessage(this);
  @override
  ListFollowerRequest copyWith(void Function(ListFollowerRequest) updates) => super.copyWith((message) => updates(message as ListFollowerRequest)) as ListFollowerRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  ListFollowerRequest createEmptyInstance() => create();
  static ListFollowerRequest create() => ListFollowerRequest._();
  static PbList<ListFollowerRequest> createRepeated() => PbList<ListFollowerRequest>();
  static ListFollowerRequest? _defaultInstance;
  static ListFollowerRequest getDefault() => _defaultInstance ??= create()..freeze();

  ListFollowerRequest_Data get data => getField(2) as ListFollowerRequest_Data;
  set data(ListFollowerRequest_Data v) => setField(2, v);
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

/// ListFollowerResponse 的嵌套 User 消息
class ListFollowerResponse_User extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('ListFollowerResponse_User', createEmptyInstance: create)
    ..aOS(1, 'userId', protoName: 'user_id')
    ..aOS(2, 'name', protoName: 'name')
    ..aOS(4, 'avatarUrl', protoName: 'avatar_url')
    ..aOB(6, 'isVip', protoName: 'is_vip')
    ..hasRequiredFields = false;

  ListFollowerResponse_User._() : super();
  factory ListFollowerResponse_User() => ListFollowerResponse_User._();
  factory ListFollowerResponse_User.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListFollowerResponse_User.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  ListFollowerResponse_User clone() => ListFollowerResponse_User()..mergeFromMessage(this);
  @override
  ListFollowerResponse_User copyWith(void Function(ListFollowerResponse_User) updates) => super.copyWith((message) => updates(message as ListFollowerResponse_User)) as ListFollowerResponse_User;
  @override
  BuilderInfo get info_ => _i;
  @override
  ListFollowerResponse_User createEmptyInstance() => create();
  static ListFollowerResponse_User create() => ListFollowerResponse_User._();
  static PbList<ListFollowerResponse_User> createRepeated() => PbList<ListFollowerResponse_User>();
  static ListFollowerResponse_User? _defaultInstance;
  static ListFollowerResponse_User getDefault() => _defaultInstance ??= create()..freeze();

  /// 用户 ID
  String get userId => getField(1) as String;
  set userId(String v) => setField(1, v);
  bool hasUserId() => hasField(1);
  void clearUserId() => clearField(1);
  /// 昵称
  String get name => getField(2) as String;
  set name(String v) => setField(2, v);
  bool hasName() => hasField(2);
  void clearName() => clearField(2);
  /// 头像 URL
  String get avatarUrl => getField(4) as String;
  set avatarUrl(String v) => setField(4, v);
  bool hasAvatarUrl() => hasField(4);
  void clearAvatarUrl() => clearField(4);
  /// 是否 VIP
  bool get isVip => getField(6) as bool;
  set isVip(bool v) => setField(6, v);
  bool hasIsVip() => hasField(6);
  void clearIsVip() => clearField(6);
}

class ListFollowerResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('ListFollowerResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..pc<ListFollowerResponse_User>(2, 'user', PbFieldType.PM, subBuilder: ListFollowerResponse_User.create, protoName: 'user')
    ..a<int>(3, 'totol', PbFieldType.O3, protoName: 'totol')
    ..hasRequiredFields = false;

  ListFollowerResponse._() : super();
  factory ListFollowerResponse() => ListFollowerResponse._();
  factory ListFollowerResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ListFollowerResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  ListFollowerResponse clone() => ListFollowerResponse()..mergeFromMessage(this);
  @override
  ListFollowerResponse copyWith(void Function(ListFollowerResponse) updates) => super.copyWith((message) => updates(message as ListFollowerResponse)) as ListFollowerResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  ListFollowerResponse createEmptyInstance() => create();
  static ListFollowerResponse create() => ListFollowerResponse._();
  static PbList<ListFollowerResponse> createRepeated() => PbList<ListFollowerResponse>();
  static ListFollowerResponse? _defaultInstance;
  static ListFollowerResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  List<ListFollowerResponse_User> get user => getField(2) as List<ListFollowerResponse_User>;
  /// 总数
  int get totol => getField(3) as int;
  set totol(int v) => setField(3, v);
  bool hasTotol() => hasField(3);
  void clearTotol() => clearField(3);
}

/// 获取私聊指令
class GetBotInstructionRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('GetBotInstructionRequest', createEmptyInstance: create)
    ..aOS(3, 'botId', protoName: 'bot_id')
    ..hasRequiredFields = false;

  GetBotInstructionRequest._() : super();
  factory GetBotInstructionRequest() => GetBotInstructionRequest._();
  factory GetBotInstructionRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetBotInstructionRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  GetBotInstructionRequest clone() => GetBotInstructionRequest()..mergeFromMessage(this);
  @override
  GetBotInstructionRequest copyWith(void Function(GetBotInstructionRequest) updates) => super.copyWith((message) => updates(message as GetBotInstructionRequest)) as GetBotInstructionRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  GetBotInstructionRequest createEmptyInstance() => create();
  static GetBotInstructionRequest create() => GetBotInstructionRequest._();
  static PbList<GetBotInstructionRequest> createRepeated() => PbList<GetBotInstructionRequest>();
  static GetBotInstructionRequest? _defaultInstance;
  static GetBotInstructionRequest getDefault() => _defaultInstance ??= create()..freeze();

  String get botId => getField(3) as String;
  set botId(String v) => setField(3, v);
  bool hasBotId() => hasField(3);
  void clearBotId() => clearField(3);
}

/// GetBotInstructionResponse 的嵌套 Data 消息
class GetBotInstructionResponse_Data extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('GetBotInstructionResponse_Data', createEmptyInstance: create)
    ..a<Int64>(1, 'commandId', PbFieldType.OU6, protoName: 'command_id')
    ..aOS(2, 'botId', protoName: 'bot_id')
    ..aOS(3, 'commandName', protoName: 'command_name')
    ..a<int>(5, 'instructionType', PbFieldType.O3, protoName: 'instruction_type')
    ..aOS(7, 'commandDefaultText', protoName: 'command_default_text')
    ..aOS(10, 'commandSettingsJson', protoName: 'command_settings_json')
    ..hasRequiredFields = false;

  GetBotInstructionResponse_Data._() : super();
  factory GetBotInstructionResponse_Data() => GetBotInstructionResponse_Data._();
  factory GetBotInstructionResponse_Data.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetBotInstructionResponse_Data.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  GetBotInstructionResponse_Data clone() => GetBotInstructionResponse_Data()..mergeFromMessage(this);
  @override
  GetBotInstructionResponse_Data copyWith(void Function(GetBotInstructionResponse_Data) updates) => super.copyWith((message) => updates(message as GetBotInstructionResponse_Data)) as GetBotInstructionResponse_Data;
  @override
  BuilderInfo get info_ => _i;
  @override
  GetBotInstructionResponse_Data createEmptyInstance() => create();
  static GetBotInstructionResponse_Data create() => GetBotInstructionResponse_Data._();
  static PbList<GetBotInstructionResponse_Data> createRepeated() => PbList<GetBotInstructionResponse_Data>();
  static GetBotInstructionResponse_Data? _defaultInstance;
  static GetBotInstructionResponse_Data getDefault() => _defaultInstance ??= create()..freeze();

  /// 指令 id
  Int64 get commandId => getField(1) as Int64;
  set commandId(Int64 v) => setField(1, v);
  bool hasCommandId() => hasField(1);
  void clearCommandId() => clearField(1);
  /// 机器人 id
  String get botId => getField(2) as String;
  set botId(String v) => setField(2, v);
  bool hasBotId() => hasField(2);
  void clearBotId() => clearField(2);
  /// 指令名称
  String get commandName => getField(3) as String;
  set commandName(String v) => setField(3, v);
  bool hasCommandName() => hasField(3);
  void clearCommandName() => clearField(3);
  /// 指令类型: 1-普通指令，2-直发指令，5-自定义输入指令
  int get instructionType => getField(5) as int;
  set instructionType(int v) => setField(5, v);
  bool hasInstructionType() => hasField(5);
  void clearInstructionType() => clearField(5);
  /// 指令输入框默认文本
  String get commandDefaultText => getField(7) as String;
  set commandDefaultText(String v) => setField(7, v);
  bool hasCommandDefaultText() => hasField(7);
  void clearCommandDefaultText() => clearField(7);
  /// 指令设置 JSON（表单指令，自定义输入指令）
  String get commandSettingsJson => getField(10) as String;
  set commandSettingsJson(String v) => setField(10, v);
  bool hasCommandSettingsJson() => hasField(10);
  void clearCommandSettingsJson() => clearField(10);
}

class GetBotInstructionResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('GetBotInstructionResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..aOM<GetBotInstructionResponse_Data>(2, 'data', subBuilder: GetBotInstructionResponse_Data.create, protoName: 'data')
    ..hasRequiredFields = false;

  GetBotInstructionResponse._() : super();
  factory GetBotInstructionResponse() => GetBotInstructionResponse._();
  factory GetBotInstructionResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetBotInstructionResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  GetBotInstructionResponse clone() => GetBotInstructionResponse()..mergeFromMessage(this);
  @override
  GetBotInstructionResponse copyWith(void Function(GetBotInstructionResponse) updates) => super.copyWith((message) => updates(message as GetBotInstructionResponse)) as GetBotInstructionResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  GetBotInstructionResponse createEmptyInstance() => create();
  static GetBotInstructionResponse create() => GetBotInstructionResponse._();
  static PbList<GetBotInstructionResponse> createRepeated() => PbList<GetBotInstructionResponse>();
  static GetBotInstructionResponse? _defaultInstance;
  static GetBotInstructionResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  GetBotInstructionResponse_Data get data => getField(2) as GetBotInstructionResponse_Data;
  set data(GetBotInstructionResponse_Data v) => setField(2, v);
  bool hasData() => hasField(2);
  void clearData() => clearField(2);
}

/// 获取群机器人列表
class GroupBotResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('GroupBotResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..pc<Bot>(2, 'bot', PbFieldType.PM, subBuilder: Bot.create, protoName: 'bot')
    ..pc<Instruction>(3, 'instruction', PbFieldType.PM, subBuilder: Instruction.create, protoName: 'instruction')
    ..pc<Menu>(4, 'menu', PbFieldType.PM, subBuilder: Menu.create, protoName: 'menu')
    ..hasRequiredFields = false;

  GroupBotResponse._() : super();
  factory GroupBotResponse() => GroupBotResponse._();
  factory GroupBotResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GroupBotResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  GroupBotResponse clone() => GroupBotResponse()..mergeFromMessage(this);
  @override
  GroupBotResponse copyWith(void Function(GroupBotResponse) updates) => super.copyWith((message) => updates(message as GroupBotResponse)) as GroupBotResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  GroupBotResponse createEmptyInstance() => create();
  static GroupBotResponse create() => GroupBotResponse._();
  static PbList<GroupBotResponse> createRepeated() => PbList<GroupBotResponse>();
  static GroupBotResponse? _defaultInstance;
  static GroupBotResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  List<Bot> get bot => getField(2) as List<Bot>;
  List<Instruction> get instruction => getField(3) as List<Instruction>;
  /// 快捷菜单相关
  List<Menu> get menu => getField(4) as List<Menu>;
}
