// lib/proto/group.pb.dart -- Group 相关 messages from full.proto
// Hand-written to be semantically equivalent to full.proto, using package:protobuf's
// GeneratedMessage API directly (protoc is not available in this environment).
// Field-level /// comments are carried over verbatim from the matching `//` comment
// in full.proto so the original field semantics stay documented.

import 'package:protobuf/protobuf.dart';
import 'package:fixnum/fixnum.dart';

import 'common/common.pb.dart';

/// 获取群聊信息
class GroupInfoRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('GroupInfoRequest', createEmptyInstance: create)
    ..aOS(2, 'groupId', protoName: 'group_id')
    ..hasRequiredFields = false;

  GroupInfoRequest._() : super();
  factory GroupInfoRequest() => GroupInfoRequest._();
  factory GroupInfoRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GroupInfoRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  GroupInfoRequest clone() => GroupInfoRequest()..mergeFromMessage(this);
  @override
  GroupInfoRequest copyWith(void Function(GroupInfoRequest) updates) => super.copyWith((message) => updates(message as GroupInfoRequest)) as GroupInfoRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  GroupInfoRequest createEmptyInstance() => create();
  static GroupInfoRequest create() => GroupInfoRequest._();
  static PbList<GroupInfoRequest> createRepeated() => PbList<GroupInfoRequest>();
  static GroupInfoRequest? _defaultInstance;
  static GroupInfoRequest getDefault() => _defaultInstance ??= create()..freeze();

  /// 群聊 ID
  String get groupId => getField(2) as String;
  set groupId(String v) => setField(2, v);
  bool hasGroupId() => hasField(2);
  void clearGroupId() => clearField(2);
}

class GroupInfoResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('GroupInfoResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..aOM<Group>(2, 'group', subBuilder: Group.create, protoName: 'group')
    ..pc<Bot>(3, 'bot', PbFieldType.PM, subBuilder: Bot.create, protoName: 'bot')
    ..hasRequiredFields = false;

  GroupInfoResponse._() : super();
  factory GroupInfoResponse() => GroupInfoResponse._();
  factory GroupInfoResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GroupInfoResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  GroupInfoResponse clone() => GroupInfoResponse()..mergeFromMessage(this);
  @override
  GroupInfoResponse copyWith(void Function(GroupInfoResponse) updates) => super.copyWith((message) => updates(message as GroupInfoResponse)) as GroupInfoResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  GroupInfoResponse createEmptyInstance() => create();
  static GroupInfoResponse create() => GroupInfoResponse._();
  static PbList<GroupInfoResponse> createRepeated() => PbList<GroupInfoResponse>();
  static GroupInfoResponse? _defaultInstance;
  static GroupInfoResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  Group get group => getField(2) as Group;
  set group(Group v) => setField(2, v);
  bool hasGroup() => hasField(2);
  void clearGroup() => clearField(2);
  List<Bot> get bot => getField(3) as List<Bot>;
}

/// 获取群成员
class GroupMemberListRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('GroupMemberListRequest', createEmptyInstance: create)
    ..aOM<RequestHeader>(1, 'header', subBuilder: RequestHeader.create, protoName: 'header')
    ..aOM<RequestPagination>(2, 'pagination', subBuilder: RequestPagination.create, protoName: 'pagination')
    ..aOS(3, 'groupId', protoName: 'group_id')
    ..aOS(4, 'memberName', protoName: 'member_name')
    ..hasRequiredFields = false;

  GroupMemberListRequest._() : super();
  factory GroupMemberListRequest() => GroupMemberListRequest._();
  factory GroupMemberListRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GroupMemberListRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  GroupMemberListRequest clone() => GroupMemberListRequest()..mergeFromMessage(this);
  @override
  GroupMemberListRequest copyWith(void Function(GroupMemberListRequest) updates) => super.copyWith((message) => updates(message as GroupMemberListRequest)) as GroupMemberListRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  GroupMemberListRequest createEmptyInstance() => create();
  static GroupMemberListRequest create() => GroupMemberListRequest._();
  static PbList<GroupMemberListRequest> createRepeated() => PbList<GroupMemberListRequest>();
  static GroupMemberListRequest? _defaultInstance;
  static GroupMemberListRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestHeader get header => getField(1) as RequestHeader;
  set header(RequestHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  RequestPagination get pagination => getField(2) as RequestPagination;
  set pagination(RequestPagination v) => setField(2, v);
  bool hasPagination() => hasField(2);
  void clearPagination() => clearField(2);
  /// 群聊 ID
  String get groupId => getField(3) as String;
  set groupId(String v) => setField(3, v);
  bool hasGroupId() => hasField(3);
  void clearGroupId() => clearField(3);
  /// 搜索关键词
  String get memberName => getField(4) as String;
  set memberName(String v) => setField(4, v);
  bool hasMemberName() => hasField(4);
  void clearMemberName() => clearField(4);
}

class User1 extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('User1', createEmptyInstance: create)
    ..aOS(1, 'userId', protoName: 'user_id')
    ..aOS(2, 'nickname', protoName: 'nickname')
    ..aInt64(3, 'nicknameId', protoName: 'nickname_id')
    ..aOS(4, 'avatarUrl', protoName: 'avatar_url')
    ..aInt64(5, 'avatarId', protoName: 'avatar_id')
    ..aInt64(6, 'isVip', protoName: 'is_vip')
    ..hasRequiredFields = false;

  User1._() : super();
  factory User1() => User1._();
  factory User1.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory User1.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  User1 clone() => User1()..mergeFromMessage(this);
  @override
  User1 copyWith(void Function(User1) updates) => super.copyWith((message) => updates(message as User1)) as User1;
  @override
  BuilderInfo get info_ => _i;
  @override
  User1 createEmptyInstance() => create();
  static User1 create() => User1._();
  static PbList<User1> createRepeated() => PbList<User1>();
  static User1? _defaultInstance;
  static User1 getDefault() => _defaultInstance ??= create()..freeze();

  String get userId => getField(1) as String;
  set userId(String v) => setField(1, v);
  bool hasUserId() => hasField(1);
  void clearUserId() => clearField(1);
  String get nickname => getField(2) as String;
  set nickname(String v) => setField(2, v);
  bool hasNickname() => hasField(2);
  void clearNickname() => clearField(2);
  Int64 get nicknameId => getField(3) as Int64;
  set nicknameId(Int64 v) => setField(3, v);
  bool hasNicknameId() => hasField(3);
  void clearNicknameId() => clearField(3);
  String get avatarUrl => getField(4) as String;
  set avatarUrl(String v) => setField(4, v);
  bool hasAvatarUrl() => hasField(4);
  void clearAvatarUrl() => clearField(4);
  Int64 get avatarId => getField(5) as Int64;
  set avatarId(Int64 v) => setField(5, v);
  bool hasAvatarId() => hasField(5);
  void clearAvatarId() => clearField(5);
  Int64 get isVip => getField(6) as Int64;
  set isVip(Int64 v) => setField(6, v);
  bool hasIsVip() => hasField(6);
  void clearIsVip() => clearField(6);
}

class GroupMember extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('GroupMember', createEmptyInstance: create)
    ..aOS(1, 'groupId', protoName: 'group_id')
    ..aOM<User1>(2, 'user', subBuilder: User1.create, protoName: 'user')
    ..a<int>(3, 'userLevel', PbFieldType.O3, protoName: 'user_level')
    ..aInt64(4, 'gag', protoName: 'gag')
    ..aInt64(5, 'isGagging', protoName: 'is_gagging')
    ..hasRequiredFields = false;

  GroupMember._() : super();
  factory GroupMember() => GroupMember._();
  factory GroupMember.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GroupMember.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  GroupMember clone() => GroupMember()..mergeFromMessage(this);
  @override
  GroupMember copyWith(void Function(GroupMember) updates) => super.copyWith((message) => updates(message as GroupMember)) as GroupMember;
  @override
  BuilderInfo get info_ => _i;
  @override
  GroupMember createEmptyInstance() => create();
  static GroupMember create() => GroupMember._();
  static PbList<GroupMember> createRepeated() => PbList<GroupMember>();
  static GroupMember? _defaultInstance;
  static GroupMember getDefault() => _defaultInstance ??= create()..freeze();

  String get groupId => getField(1) as String;
  set groupId(String v) => setField(1, v);
  bool hasGroupId() => hasField(1);
  void clearGroupId() => clearField(1);
  User1 get user => getField(2) as User1;
  set user(User1 v) => setField(2, v);
  bool hasUser() => hasField(2);
  void clearUser() => clearField(2);
  /// 权限等级, 群主 100 管理员 2 普通用户无/0
  int get userLevel => getField(3) as int;
  set userLevel(int v) => setField(3, v);
  bool hasUserLevel() => hasField(3);
  void clearUserLevel() => clearField(3);
  /// 禁言时间戳
  Int64 get gag => getField(4) as Int64;
  set gag(Int64 v) => setField(4, v);
  bool hasGag() => hasField(4);
  void clearGag() => clearField(4);
  /// 是否被禁言
  Int64 get isGagging => getField(5) as Int64;
  set isGagging(Int64 v) => setField(5, v);
  bool hasIsGagging() => hasField(5);
  void clearIsGagging() => clearField(5);
}

class GroupMemberListResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('GroupMemberListResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..pc<GroupMember>(2, 'members', PbFieldType.PM, subBuilder: GroupMember.create, protoName: 'members')
    ..aInt64(3, 'membersTotal', protoName: 'members_total')
    ..hasRequiredFields = false;

  GroupMemberListResponse._() : super();
  factory GroupMemberListResponse() => GroupMemberListResponse._();
  factory GroupMemberListResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GroupMemberListResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  GroupMemberListResponse clone() => GroupMemberListResponse()..mergeFromMessage(this);
  @override
  GroupMemberListResponse copyWith(void Function(GroupMemberListResponse) updates) => super.copyWith((message) => updates(message as GroupMemberListResponse)) as GroupMemberListResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  GroupMemberListResponse createEmptyInstance() => create();
  static GroupMemberListResponse create() => GroupMemberListResponse._();
  static PbList<GroupMemberListResponse> createRepeated() => PbList<GroupMemberListResponse>();
  static GroupMemberListResponse? _defaultInstance;
  static GroupMemberListResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  List<GroupMember> get members => getField(2) as List<GroupMember>;
  /// 总数
  Int64 get membersTotal => getField(3) as Int64;
  set membersTotal(Int64 v) => setField(3, v);
  bool hasMembersTotal() => hasField(3);
  void clearMembersTotal() => clearField(3);
}

/// 编辑群信息
class GroupEditRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('GroupEditRequest', createEmptyInstance: create)
    ..aOM<RequestHeader>(1, 'header', subBuilder: RequestHeader.create, protoName: 'header')
    ..aOS(2, 'chatId', protoName: 'chat_id')
    ..aOS(3, 'name', protoName: 'name')
    ..aOS(4, 'introduction', protoName: 'introduction')
    ..aOS(5, 'avatarUrl', protoName: 'avatar_url')
    ..aInt64(6, 'alwaysAgree', protoName: 'always_agree')
    ..aInt64(7, 'readHistory', protoName: 'read_history')
    ..aOS(8, 'category', protoName: 'category')
    ..aInt64(9, 'categoryId', protoName: 'category_id')
    ..a<int>(10, 'private', PbFieldType.O3, protoName: 'private')
    ..aInt64(11, 'hideMember', protoName: 'hide_member')
    ..aInt64(12, 'blockFriends', protoName: 'block_friends')
    ..hasRequiredFields = false;

  GroupEditRequest._() : super();
  factory GroupEditRequest() => GroupEditRequest._();
  factory GroupEditRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GroupEditRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  GroupEditRequest clone() => GroupEditRequest()..mergeFromMessage(this);
  @override
  GroupEditRequest copyWith(void Function(GroupEditRequest) updates) => super.copyWith((message) => updates(message as GroupEditRequest)) as GroupEditRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  GroupEditRequest createEmptyInstance() => create();
  static GroupEditRequest create() => GroupEditRequest._();
  static PbList<GroupEditRequest> createRepeated() => PbList<GroupEditRequest>();
  static GroupEditRequest? _defaultInstance;
  static GroupEditRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestHeader get header => getField(1) as RequestHeader;
  set header(RequestHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 目标群聊 ID
  String get chatId => getField(2) as String;
  set chatId(String v) => setField(2, v);
  bool hasChatId() => hasField(2);
  void clearChatId() => clearField(2);
  /// 群聊名称
  String get name => getField(3) as String;
  set name(String v) => setField(3, v);
  bool hasName() => hasField(3);
  void clearName() => clearField(3);
  /// 群聊简介
  String get introduction => getField(4) as String;
  set introduction(String v) => setField(4, v);
  bool hasIntroduction() => hasField(4);
  void clearIntroduction() => clearField(4);
  /// 群聊头像 url
  String get avatarUrl => getField(5) as String;
  set avatarUrl(String v) => setField(5, v);
  bool hasAvatarUrl() => hasField(5);
  void clearAvatarUrl() => clearField(5);
  /// 进群免审核,1 为开启
  Int64 get alwaysAgree => getField(6) as Int64;
  set alwaysAgree(Int64 v) => setField(6, v);
  bool hasAlwaysAgree() => hasField(6);
  void clearAlwaysAgree() => clearField(6);
  /// 历史消息,1 为开启
  Int64 get readHistory => getField(7) as Int64;
  set readHistory(Int64 v) => setField(7, v);
  bool hasReadHistory() => hasField(7);
  void clearReadHistory() => clearField(7);
  /// 分类名
  String get category => getField(8) as String;
  set category(String v) => setField(8, v);
  bool hasCategory() => hasField(8);
  void clearCategory() => clearField(8);
  /// 分类 ID
  Int64 get categoryId => getField(9) as Int64;
  set categoryId(Int64 v) => setField(9, v);
  bool hasCategoryId() => hasField(9);
  void clearCategoryId() => clearField(9);
  /// 是否私有,1 为私有
  int get private => getField(10) as int;
  set private(int v) => setField(10, v);
  bool hasPrivate() => hasField(10);
  void clearPrivate() => clearField(10);
  /// 隐藏群成员
  Int64 get hideMember => getField(11) as Int64;
  set hideMember(Int64 v) => setField(11, v);
  bool hasHideMember() => hasField(11);
  void clearHideMember() => clearField(11);
  /// 禁止群成员互相加好友。注：未上线功能
  Int64 get blockFriends => getField(12) as Int64;
  set blockFriends(Int64 v) => setField(12, v);
  bool hasBlockFriends() => hasField(12);
  void clearBlockFriends() => clearField(12);
}

/// 获取群机器人列表
class BotListRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('BotListRequest', createEmptyInstance: create)
    ..aOS(2, 'groupId', protoName: 'group_id')
    ..hasRequiredFields = false;

  BotListRequest._() : super();
  factory BotListRequest() => BotListRequest._();
  factory BotListRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory BotListRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  BotListRequest clone() => BotListRequest()..mergeFromMessage(this);
  @override
  BotListRequest copyWith(void Function(BotListRequest) updates) => super.copyWith((message) => updates(message as BotListRequest)) as BotListRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  BotListRequest createEmptyInstance() => create();
  static BotListRequest create() => BotListRequest._();
  static PbList<BotListRequest> createRepeated() => PbList<BotListRequest>();
  static BotListRequest? _defaultInstance;
  static BotListRequest getDefault() => _defaultInstance ??= create()..freeze();

  /// 群聊 ID
  String get groupId => getField(2) as String;
  set groupId(String v) => setField(2, v);
  bool hasGroupId() => hasField(2);
  void clearGroupId() => clearField(2);
}

/// 创建群聊
class CreateGroupRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('CreateGroupRequest', createEmptyInstance: create)
    ..aOS(2, 'name', protoName: 'name')
    ..aOS(3, 'introduction', protoName: 'introduction')
    ..aOS(4, 'avatarUrl', protoName: 'avatar_url')
    ..hasRequiredFields = false;

  CreateGroupRequest._() : super();
  factory CreateGroupRequest() => CreateGroupRequest._();
  factory CreateGroupRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CreateGroupRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  CreateGroupRequest clone() => CreateGroupRequest()..mergeFromMessage(this);
  @override
  CreateGroupRequest copyWith(void Function(CreateGroupRequest) updates) => super.copyWith((message) => updates(message as CreateGroupRequest)) as CreateGroupRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  CreateGroupRequest createEmptyInstance() => create();
  static CreateGroupRequest create() => CreateGroupRequest._();
  static PbList<CreateGroupRequest> createRepeated() => PbList<CreateGroupRequest>();
  static CreateGroupRequest? _defaultInstance;
  static CreateGroupRequest getDefault() => _defaultInstance ??= create()..freeze();

  /// 群聊名称
  String get name => getField(2) as String;
  set name(String v) => setField(2, v);
  bool hasName() => hasField(2);
  void clearName() => clearField(2);
  /// 群简介
  String get introduction => getField(3) as String;
  set introduction(String v) => setField(3, v);
  bool hasIntroduction() => hasField(3);
  void clearIntroduction() => clearField(3);
  /// 头像 URL
  String get avatarUrl => getField(4) as String;
  set avatarUrl(String v) => setField(4, v);
  bool hasAvatarUrl() => hasField(4);
  void clearAvatarUrl() => clearField(4);
}

class CreateGroupResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('CreateGroupResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..aOS(2, 'groupId', protoName: 'group_id')
    ..hasRequiredFields = false;

  CreateGroupResponse._() : super();
  factory CreateGroupResponse() => CreateGroupResponse._();
  factory CreateGroupResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory CreateGroupResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  CreateGroupResponse clone() => CreateGroupResponse()..mergeFromMessage(this);
  @override
  CreateGroupResponse copyWith(void Function(CreateGroupResponse) updates) => super.copyWith((message) => updates(message as CreateGroupResponse)) as CreateGroupResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  CreateGroupResponse createEmptyInstance() => create();
  static CreateGroupResponse create() => CreateGroupResponse._();
  static PbList<CreateGroupResponse> createRepeated() => PbList<CreateGroupResponse>();
  static CreateGroupResponse? _defaultInstance;
  static CreateGroupResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 新群聊 ID
  String get groupId => getField(2) as String;
  set groupId(String v) => setField(2, v);
  bool hasGroupId() => hasField(2);
  void clearGroupId() => clearField(2);
}

/// 解散群聊
class DismissGroupRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('DismissGroupRequest', createEmptyInstance: create)
    ..aOS(2, 'groupId', protoName: 'group_id')
    ..hasRequiredFields = false;

  DismissGroupRequest._() : super();
  factory DismissGroupRequest() => DismissGroupRequest._();
  factory DismissGroupRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory DismissGroupRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  DismissGroupRequest clone() => DismissGroupRequest()..mergeFromMessage(this);
  @override
  DismissGroupRequest copyWith(void Function(DismissGroupRequest) updates) => super.copyWith((message) => updates(message as DismissGroupRequest)) as DismissGroupRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  DismissGroupRequest createEmptyInstance() => create();
  static DismissGroupRequest create() => DismissGroupRequest._();
  static PbList<DismissGroupRequest> createRepeated() => PbList<DismissGroupRequest>();
  static DismissGroupRequest? _defaultInstance;
  static DismissGroupRequest getDefault() => _defaultInstance ??= create()..freeze();

  String get groupId => getField(2) as String;
  set groupId(String v) => setField(2, v);
  bool hasGroupId() => hasField(2);
  void clearGroupId() => clearField(2);
}
