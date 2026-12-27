// lib/proto/user.pb.dart -- User 相关 messages from full.proto
// Hand-written to be semantically equivalent to full.proto, using package:protobuf's
// GeneratedMessage API directly (protoc is not available in this environment).
// Field-level /// comments are carried over verbatim from the matching `//` comment
// in full.proto so the original field semantics stay documented.

import 'package:protobuf/protobuf.dart';
import 'package:fixnum/fixnum.dart';

import 'common/common.pb.dart';

class User extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('User', createEmptyInstance: create)
    ..aOS(1, 'userId', protoName: 'user_id')
    ..aOS(2, 'nickname', protoName: 'nickname')
    ..aInt64(3, 'nicknameId', protoName: 'nickname_id')
    ..aOS(4, 'avatarUrl', protoName: 'avatar_url')
    ..aInt64(5, 'avatarId', protoName: 'avatar_id')
    ..aOS(6, 'phone', protoName: 'phone')
    ..aOS(7, 'email', protoName: 'email')
    ..a<double>(8, 'goldCoinAmount', PbFieldType.OD, protoName: 'gold_coin_amount')
    ..aInt64(9, 'isVip', protoName: 'is_vip')
    ..aInt64(10, 'vipEndTime', protoName: 'vip_end_time')
    ..aInt64(11, 'vipStatus', protoName: 'vip_status')
    ..aOS(12, 'inviteCode', protoName: 'invite_code')
    ..a<double>(13, 'tokenCount', PbFieldType.OD, protoName: 'token_count')
    ..hasRequiredFields = false;

  User._() : super();
  factory User() => User._();
  factory User.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory User.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  User clone() => User()..mergeFromMessage(this);
  @override
  User copyWith(void Function(User) updates) => super.copyWith((message) => updates(message as User)) as User;
  @override
  BuilderInfo get info_ => _i;
  @override
  User createEmptyInstance() => create();
  static User create() => User._();
  static PbList<User> createRepeated() => PbList<User>();
  static User? _defaultInstance;
  static User getDefault() => _defaultInstance ??= create()..freeze();

  /// 用户 ID
  String get userId => getField(1) as String;
  set userId(String v) => setField(1, v);
  bool hasUserId() => hasField(1);
  void clearUserId() => clearField(1);
  /// 用户名
  String get nickname => getField(2) as String;
  set nickname(String v) => setField(2, v);
  bool hasNickname() => hasField(2);
  void clearNickname() => clearField(2);
  Int64 get nicknameId => getField(3) as Int64;
  set nicknameId(Int64 v) => setField(3, v);
  bool hasNicknameId() => hasField(3);
  void clearNicknameId() => clearField(3);
  /// 头像 URL
  String get avatarUrl => getField(4) as String;
  set avatarUrl(String v) => setField(4, v);
  bool hasAvatarUrl() => hasField(4);
  void clearAvatarUrl() => clearField(4);
  /// 头像 ID
  Int64 get avatarId => getField(5) as Int64;
  set avatarId(Int64 v) => setField(5, v);
  bool hasAvatarId() => hasField(5);
  void clearAvatarId() => clearField(5);
  /// 手机号
  String get phone => getField(6) as String;
  set phone(String v) => setField(6, v);
  bool hasPhone() => hasField(6);
  void clearPhone() => clearField(6);
  /// 邮箱
  String get email => getField(7) as String;
  set email(String v) => setField(7, v);
  bool hasEmail() => hasField(7);
  void clearEmail() => clearField(7);
  /// 金币数
  double get goldCoinAmount => getField(8) as double;
  set goldCoinAmount(double v) => setField(8, v);
  bool hasGoldCoinAmount() => hasField(8);
  void clearGoldCoinAmount() => clearField(8);
  /// 是否为 VIP
  Int64 get isVip => getField(9) as Int64;
  set isVip(Int64 v) => setField(9, v);
  bool hasIsVip() => hasField(9);
  void clearIsVip() => clearField(9);
  /// VIP 过期时间
  Int64 get vipEndTime => getField(10) as Int64;
  set vipEndTime(Int64 v) => setField(10, v);
  bool hasVipEndTime() => hasField(10);
  void clearVipEndTime() => clearField(10);
  /// VIP 开通状态
  Int64 get vipStatus => getField(11) as Int64;
  set vipStatus(Int64 v) => setField(11, v);
  bool hasVipStatus() => hasField(11);
  void clearVipStatus() => clearField(11);
  /// 邀请码
  String get inviteCode => getField(12) as String;
  set inviteCode(String v) => setField(12, v);
  bool hasInviteCode() => hasField(12);
  void clearInviteCode() => clearField(12);
  double get tokenCount => getField(13) as double;
  set tokenCount(double v) => setField(13, v);
  bool hasTokenCount() => hasField(13);
  void clearTokenCount() => clearField(13);
}

/// 获取用户自身信息
class UserInfoResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('UserInfoResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..aOM<User>(2, 'user', subBuilder: User.create, protoName: 'user')
    ..hasRequiredFields = false;

  UserInfoResponse._() : super();
  factory UserInfoResponse() => UserInfoResponse._();
  factory UserInfoResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory UserInfoResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  UserInfoResponse clone() => UserInfoResponse()..mergeFromMessage(this);
  @override
  UserInfoResponse copyWith(void Function(UserInfoResponse) updates) => super.copyWith((message) => updates(message as UserInfoResponse)) as UserInfoResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  UserInfoResponse createEmptyInstance() => create();
  static UserInfoResponse create() => UserInfoResponse._();
  static PbList<UserInfoResponse> createRepeated() => PbList<UserInfoResponse>();
  static UserInfoResponse? _defaultInstance;
  static UserInfoResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  User get user => getField(2) as User;
  set user(User v) => setField(2, v);
  bool hasUser() => hasField(2);
  void clearUser() => clearField(2);
}

/// 获取用户信息
class UserGetRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('UserGetRequest', createEmptyInstance: create)
    ..aOM<RequestHeader>(1, 'header', subBuilder: RequestHeader.create, protoName: 'header')
    ..aOS(2, 'userId', protoName: 'user_id')
    ..hasRequiredFields = false;

  UserGetRequest._() : super();
  factory UserGetRequest() => UserGetRequest._();
  factory UserGetRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory UserGetRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  UserGetRequest clone() => UserGetRequest()..mergeFromMessage(this);
  @override
  UserGetRequest copyWith(void Function(UserGetRequest) updates) => super.copyWith((message) => updates(message as UserGetRequest)) as UserGetRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  UserGetRequest createEmptyInstance() => create();
  static UserGetRequest create() => UserGetRequest._();
  static PbList<UserGetRequest> createRepeated() => PbList<UserGetRequest>();
  static UserGetRequest? _defaultInstance;
  static UserGetRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestHeader get header => getField(1) as RequestHeader;
  set header(RequestHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  String get userId => getField(2) as String;
  set userId(String v) => setField(2, v);
  bool hasUserId() => hasField(2);
  void clearUserId() => clearField(2);
}

class User2 extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('User2', createEmptyInstance: create)
    ..aOS(1, 'userId', protoName: 'user_id')
    ..aOS(2, 'nickname', protoName: 'nickname')
    ..aInt64(3, 'nicknameId', protoName: 'nickname_id')
    ..aOS(4, 'avatarUrl', protoName: 'avatar_url')
    ..aInt64(5, 'avatarId', protoName: 'avatar_id')
    ..pc<Medal>(6, 'medals', PbFieldType.PM, subBuilder: Medal.create, protoName: 'medals')
    ..aOS(7, 'registerTimeText', protoName: 'register_time_text')
    ..a<int>(8, 'noNotify', PbFieldType.O3, protoName: 'no_notify')
    ..aInt64(9, 'banId', protoName: 'ban_id')
    ..aInt64(10, 'banEndTime', protoName: 'ban_end_time')
    ..aInt64(11, 'onLineDay', protoName: 'on_line_day')
    ..aInt64(12, 'continuousOnLineDay', protoName: 'continuous_on_line_day')
    ..aInt64(13, 'isVip', protoName: 'is_vip')
    ..aInt64(14, 'vipEndTime', protoName: 'vip_end_time')
    ..aInt64(15, 'vipStatus', protoName: 'vip_status')
    ..a<int>(16, 'blackList', PbFieldType.O3, protoName: 'black_list')
    ..aInt64(17, 'isSticky', protoName: 'is_sticky')
    ..aOM<UserRemarks>(18, 'remarks', subBuilder: UserRemarks.create, protoName: 'remarks')
    ..aOM<UserAttr>(19, 'attr', subBuilder: UserAttr.create, protoName: 'attr')
    ..aOS(20, 'country', protoName: 'country')
    ..aOS(21, 'banReason', protoName: 'ban_reason')
    ..hasRequiredFields = false;

  User2._() : super();
  factory User2() => User2._();
  factory User2.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory User2.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  User2 clone() => User2()..mergeFromMessage(this);
  @override
  User2 copyWith(void Function(User2) updates) => super.copyWith((message) => updates(message as User2)) as User2;
  @override
  BuilderInfo get info_ => _i;
  @override
  User2 createEmptyInstance() => create();
  static User2 create() => User2._();
  static PbList<User2> createRepeated() => PbList<User2>();
  static User2? _defaultInstance;
  static User2 getDefault() => _defaultInstance ??= create()..freeze();

  /// 用户 id
  String get userId => getField(1) as String;
  set userId(String v) => setField(1, v);
  bool hasUserId() => hasField(1);
  void clearUserId() => clearField(1);
  /// 用户名
  String get nickname => getField(2) as String;
  set nickname(String v) => setField(2, v);
  bool hasNickname() => hasField(2);
  void clearNickname() => clearField(2);
  /// 名称 ID
  Int64 get nicknameId => getField(3) as Int64;
  set nicknameId(Int64 v) => setField(3, v);
  bool hasNicknameId() => hasField(3);
  void clearNicknameId() => clearField(3);
  /// 头像 URL
  String get avatarUrl => getField(4) as String;
  set avatarUrl(String v) => setField(4, v);
  bool hasAvatarUrl() => hasField(4);
  void clearAvatarUrl() => clearField(4);
  /// 头像 ID
  Int64 get avatarId => getField(5) as Int64;
  set avatarId(Int64 v) => setField(5, v);
  bool hasAvatarId() => hasField(5);
  void clearAvatarId() => clearField(5);
  /// 勋章信息
  List<Medal> get medals => getField(6) as List<Medal>;
  /// 注册时间,格式: YYYY-MM-DD hh:mm:ss
  String get registerTimeText => getField(7) as String;
  set registerTimeText(String v) => setField(7, v);
  bool hasRegisterTimeText() => hasField(7);
  void clearRegisterTimeText() => clearField(7);
  /// 免打扰
  int get noNotify => getField(8) as int;
  set noNotify(int v) => setField(8, v);
  bool hasNoNotify() => hasField(8);
  void clearNoNotify() => clearField(8);
  /// 封禁 ID
  Int64 get banId => getField(9) as Int64;
  set banId(Int64 v) => setField(9, v);
  bool hasBanId() => hasField(9);
  void clearBanId() => clearField(9);
  /// 封禁结束时间(时间戳),永久无此项
  Int64 get banEndTime => getField(10) as Int64;
  set banEndTime(Int64 v) => setField(10, v);
  bool hasBanEndTime() => hasField(10);
  void clearBanEndTime() => clearField(10);
  /// 在线天数
  Int64 get onLineDay => getField(11) as Int64;
  set onLineDay(Int64 v) => setField(11, v);
  bool hasOnLineDay() => hasField(11);
  void clearOnLineDay() => clearField(11);
  /// 连续在线天数
  Int64 get continuousOnLineDay => getField(12) as Int64;
  set continuousOnLineDay(Int64 v) => setField(12, v);
  bool hasContinuousOnLineDay() => hasField(12);
  void clearContinuousOnLineDay() => clearField(12);
  /// 是否为 vip
  Int64 get isVip => getField(13) as Int64;
  set isVip(Int64 v) => setField(13, v);
  bool hasIsVip() => hasField(13);
  void clearIsVip() => clearField(13);
  /// VIP 过期时间(时间戳)
  Int64 get vipEndTime => getField(14) as Int64;
  set vipEndTime(Int64 v) => setField(14, v);
  bool hasVipEndTime() => hasField(14);
  void clearVipEndTime() => clearField(14);
  /// VIP 情况
  Int64 get vipStatus => getField(15) as Int64;
  set vipStatus(Int64 v) => setField(15, v);
  bool hasVipStatus() => hasField(15);
  void clearVipStatus() => clearField(15);
  /// 黑名单
  int get blackList => getField(16) as int;
  set blackList(int v) => setField(16, v);
  bool hasBlackList() => hasField(16);
  void clearBlackList() => clearField(16);
  /// 置顶会话
  Int64 get isSticky => getField(17) as Int64;
  set isSticky(Int64 v) => setField(17, v);
  bool hasIsSticky() => hasField(17);
  void clearIsSticky() => clearField(17);
  /// 备注信息
  UserRemarks get remarks => getField(18) as UserRemarks;
  set remarks(UserRemarks v) => setField(18, v);
  bool hasRemarks() => hasField(18);
  void clearRemarks() => clearField(18);
  /// 用户资料信息
  UserAttr get attr => getField(19) as UserAttr;
  set attr(UserAttr v) => setField(19, v);
  bool hasAttr() => hasField(19);
  void clearAttr() => clearField(19);
  /// IP归属地（国家）
  String get country => getField(20) as String;
  set country(String v) => setField(20, v);
  bool hasCountry() => hasField(20);
  void clearCountry() => clearField(20);
  /// 封禁原因
  String get banReason => getField(21) as String;
  set banReason(String v) => setField(21, v);
  bool hasBanReason() => hasField(21);
  void clearBanReason() => clearField(21);
}

/// 4402 该用户不存在；7100 因违反相关规定，该用户被封禁
class UserGetResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('UserGetResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..aOM<User2>(2, 'user', subBuilder: User2.create, protoName: 'user')
    ..hasRequiredFields = false;

  UserGetResponse._() : super();
  factory UserGetResponse() => UserGetResponse._();
  factory UserGetResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory UserGetResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  UserGetResponse clone() => UserGetResponse()..mergeFromMessage(this);
  @override
  UserGetResponse copyWith(void Function(UserGetResponse) updates) => super.copyWith((message) => updates(message as UserGetResponse)) as UserGetResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  UserGetResponse createEmptyInstance() => create();
  static UserGetResponse create() => UserGetResponse._();
  static PbList<UserGetResponse> createRepeated() => PbList<UserGetResponse>();
  static UserGetResponse? _defaultInstance;
  static UserGetResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 数据
  User2 get user => getField(2) as User2;
  set user(User2 v) => setField(2, v);
  bool hasUser() => hasField(2);
  void clearUser() => clearField(2);
}

/// 获取自身勋章
class GetSelfMedal extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('GetSelfMedal', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..pc<Medal>(2, 'medal', PbFieldType.PM, subBuilder: Medal.create, protoName: 'medal')
    ..hasRequiredFields = false;

  GetSelfMedal._() : super();
  factory GetSelfMedal() => GetSelfMedal._();
  factory GetSelfMedal.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory GetSelfMedal.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  GetSelfMedal clone() => GetSelfMedal()..mergeFromMessage(this);
  @override
  GetSelfMedal copyWith(void Function(GetSelfMedal) updates) => super.copyWith((message) => updates(message as GetSelfMedal)) as GetSelfMedal;
  @override
  BuilderInfo get info_ => _i;
  @override
  GetSelfMedal createEmptyInstance() => create();
  static GetSelfMedal create() => GetSelfMedal._();
  static PbList<GetSelfMedal> createRepeated() => PbList<GetSelfMedal>();
  static GetSelfMedal? _defaultInstance;
  static GetSelfMedal getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 勋章信息
  List<Medal> get medal => getField(2) as List<Medal>;
}

/// 编辑昵称/头像共用
class UserEditRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('UserEditRequest', createEmptyInstance: create)
    ..aOM<RequestHeader>(1, 'header', subBuilder: RequestHeader.create, protoName: 'header')
    ..aOS(2, 'avatarUrl', protoName: 'avatar_url')
    ..aOS(3, 'nickname', protoName: 'nickname')
    ..hasRequiredFields = false;

  UserEditRequest._() : super();
  factory UserEditRequest() => UserEditRequest._();
  factory UserEditRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory UserEditRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  UserEditRequest clone() => UserEditRequest()..mergeFromMessage(this);
  @override
  UserEditRequest copyWith(void Function(UserEditRequest) updates) => super.copyWith((message) => updates(message as UserEditRequest)) as UserEditRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  UserEditRequest createEmptyInstance() => create();
  static UserEditRequest create() => UserEditRequest._();
  static PbList<UserEditRequest> createRepeated() => PbList<UserEditRequest>();
  static UserEditRequest? _defaultInstance;
  static UserEditRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestHeader get header => getField(1) as RequestHeader;
  set header(RequestHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 完整 URL(https://...)
  String get avatarUrl => getField(2) as String;
  set avatarUrl(String v) => setField(2, v);
  bool hasAvatarUrl() => hasField(2);
  void clearAvatarUrl() => clearField(2);
  /// 修改后的名称
  String get nickname => getField(3) as String;
  set nickname(String v) => setField(3, v);
  bool hasNickname() => hasField(3);
  void clearNickname() => clearField(3);
}

class UserEditResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('UserEditResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..hasRequiredFields = false;

  UserEditResponse._() : super();
  factory UserEditResponse() => UserEditResponse._();
  factory UserEditResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory UserEditResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  UserEditResponse clone() => UserEditResponse()..mergeFromMessage(this);
  @override
  UserEditResponse copyWith(void Function(UserEditResponse) updates) => super.copyWith((message) => updates(message as UserEditResponse)) as UserEditResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  UserEditResponse createEmptyInstance() => create();
  static UserEditResponse create() => UserEditResponse._();
  static PbList<UserEditResponse> createRepeated() => PbList<UserEditResponse>();
  static UserEditResponse? _defaultInstance;
  static UserEditResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
}

/// 在线设备列表
class ClientsInfo extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('ClientsInfo', createEmptyInstance: create)
    ..aOS(1, 'userId', protoName: 'user_id')
    ..aOS(3, 'platform', protoName: 'platform')
    ..aOS(4, 'deviceId', protoName: 'device_id')
    ..aInt64(5, 'loginTimestamp', protoName: 'login_timestamp')
    ..hasRequiredFields = false;

  ClientsInfo._() : super();
  factory ClientsInfo() => ClientsInfo._();
  factory ClientsInfo.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ClientsInfo.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  ClientsInfo clone() => ClientsInfo()..mergeFromMessage(this);
  @override
  ClientsInfo copyWith(void Function(ClientsInfo) updates) => super.copyWith((message) => updates(message as ClientsInfo)) as ClientsInfo;
  @override
  BuilderInfo get info_ => _i;
  @override
  ClientsInfo createEmptyInstance() => create();
  static ClientsInfo create() => ClientsInfo._();
  static PbList<ClientsInfo> createRepeated() => PbList<ClientsInfo>();
  static ClientsInfo? _defaultInstance;
  static ClientsInfo getDefault() => _defaultInstance ??= create()..freeze();

  /// 用户id
  String get userId => getField(1) as String;
  set userId(String v) => setField(1, v);
  bool hasUserId() => hasField(1);
  void clearUserId() => clearField(1);
  /// "android"/"windows"/"Web"
  String get platform => getField(3) as String;
  set platform(String v) => setField(3, v);
  bool hasPlatform() => hasField(3);
  void clearPlatform() => clearField(3);
  /// 设备ID
  String get deviceId => getField(4) as String;
  set deviceId(String v) => setField(4, v);
  bool hasDeviceId() => hasField(4);
  void clearDeviceId() => clearField(4);
  /// 上线时间戳
  Int64 get loginTimestamp => getField(5) as Int64;
  set loginTimestamp(Int64 v) => setField(5, v);
  bool hasLoginTimestamp() => hasField(5);
  void clearLoginTimestamp() => clearField(5);
}

/// 在线设备
class ClientsResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('ClientsResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..pc<ClientsInfo>(2, 'devices', PbFieldType.PM, subBuilder: ClientsInfo.create, protoName: 'devices')
    ..hasRequiredFields = false;

  ClientsResponse._() : super();
  factory ClientsResponse() => ClientsResponse._();
  factory ClientsResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ClientsResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  ClientsResponse clone() => ClientsResponse()..mergeFromMessage(this);
  @override
  ClientsResponse copyWith(void Function(ClientsResponse) updates) => super.copyWith((message) => updates(message as ClientsResponse)) as ClientsResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  ClientsResponse createEmptyInstance() => create();
  static ClientsResponse create() => ClientsResponse._();
  static PbList<ClientsResponse> createRepeated() => PbList<ClientsResponse>();
  static ClientsResponse? _defaultInstance;
  static ClientsResponse getDefault() => _defaultInstance ??= create()..freeze();

  /// 响应状态
  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 设备列表（多个）
  List<ClientsInfo> get devices => getField(2) as List<ClientsInfo>;
}
