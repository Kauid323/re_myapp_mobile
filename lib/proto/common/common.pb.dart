// lib/proto/common/common.pb.dart -- shared messages from full.proto (共用区)
// Hand-written to be semantically equivalent to full.proto, using package:protobuf's
// GeneratedMessage API directly (protoc is not available in this environment).
// Field-level /// comments are carried over verbatim from the matching `//` comment
// in full.proto so the original field semantics stay documented.

import 'package:protobuf/protobuf.dart';
import 'package:fixnum/fixnum.dart';

import 'common.pbenum.dart';

/// 响应头
class ResponseHeader extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('ResponseHeader', createEmptyInstance: create)
    ..aInt64(1, 'trackId', protoName: 'track_id')
    ..a<CodeStatus>(2, 'code', PbFieldType.OE, defaultOrMaker: CodeStatus.CS_UNKNOWN, valueOf: CodeStatus.valueOf, enumValues: CodeStatus.values, protoName: 'code')
    ..aOS(3, 'message', protoName: 'message')
    ..hasRequiredFields = false;

  ResponseHeader._() : super();
  factory ResponseHeader() => ResponseHeader._();
  factory ResponseHeader.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ResponseHeader.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  ResponseHeader clone() => ResponseHeader()..mergeFromMessage(this);
  @override
  ResponseHeader copyWith(void Function(ResponseHeader) updates) => super.copyWith((message) => updates(message as ResponseHeader)) as ResponseHeader;
  @override
  BuilderInfo get info_ => _i;
  @override
  ResponseHeader createEmptyInstance() => create();
  static ResponseHeader create() => ResponseHeader._();
  static PbList<ResponseHeader> createRepeated() => PbList<ResponseHeader>();
  static ResponseHeader? _defaultInstance;
  static ResponseHeader getDefault() => _defaultInstance ??= create()..freeze();

  Int64 get trackId => getField(1) as Int64;
  set trackId(Int64 v) => setField(1, v);
  bool hasTrackId() => hasField(1);
  void clearTrackId() => clearField(1);
  CodeStatus get code => getField(2) as CodeStatus;
  set code(CodeStatus v) => setField(2, v);
  bool hasCode() => hasField(2);
  void clearCode() => clearField(2);
  String get message => getField(3) as String;
  set message(String v) => setField(3, v);
  bool hasMessage() => hasField(3);
  void clearMessage() => clearField(3);
}

/// 请求头（没用）：事实上没什么用，客户端可不填（官方自己都不填）
class RequestHeader extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('RequestHeader', createEmptyInstance: create)
    ..aInt64(1, 'reqId', protoName: 'req_id')
    ..aInt64(2, 'userId', protoName: 'user_id')
    ..hasRequiredFields = false;

  RequestHeader._() : super();
  factory RequestHeader() => RequestHeader._();
  factory RequestHeader.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory RequestHeader.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  RequestHeader clone() => RequestHeader()..mergeFromMessage(this);
  @override
  RequestHeader copyWith(void Function(RequestHeader) updates) => super.copyWith((message) => updates(message as RequestHeader)) as RequestHeader;
  @override
  BuilderInfo get info_ => _i;
  @override
  RequestHeader createEmptyInstance() => create();
  static RequestHeader create() => RequestHeader._();
  static PbList<RequestHeader> createRepeated() => PbList<RequestHeader>();
  static RequestHeader? _defaultInstance;
  static RequestHeader getDefault() => _defaultInstance ??= create()..freeze();

  Int64 get reqId => getField(1) as Int64;
  set reqId(Int64 v) => setField(1, v);
  bool hasReqId() => hasField(1);
  void clearReqId() => clearField(1);
  Int64 get userId => getField(2) as Int64;
  set userId(Int64 v) => setField(2, v);
  bool hasUserId() => hasField(2);
  void clearUserId() => clearField(2);
}

/// 分页参数
class RequestPagination extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('RequestPagination', createEmptyInstance: create)
    ..a<int>(1, 'size', PbFieldType.O3, protoName: 'size')
    ..a<int>(2, 'page', PbFieldType.O3, protoName: 'page')
    ..hasRequiredFields = false;

  RequestPagination._() : super();
  factory RequestPagination() => RequestPagination._();
  factory RequestPagination.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory RequestPagination.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  RequestPagination clone() => RequestPagination()..mergeFromMessage(this);
  @override
  RequestPagination copyWith(void Function(RequestPagination) updates) => super.copyWith((message) => updates(message as RequestPagination)) as RequestPagination;
  @override
  BuilderInfo get info_ => _i;
  @override
  RequestPagination createEmptyInstance() => create();
  static RequestPagination create() => RequestPagination._();
  static PbList<RequestPagination> createRepeated() => PbList<RequestPagination>();
  static RequestPagination? _defaultInstance;
  static RequestPagination getDefault() => _defaultInstance ??= create()..freeze();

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

/// 勋章信息
class Medal extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('Medal', createEmptyInstance: create)
    ..aInt64(1, 'id', protoName: 'id')
    ..aOS(2, 'name', protoName: 'name')
    ..aOS(3, 'desc', protoName: 'desc')
    ..aOS(4, 'imageUrl', protoName: 'image_url')
    ..aInt64(5, 'sort', protoName: 'sort')
    ..hasRequiredFields = false;

  Medal._() : super();
  factory Medal() => Medal._();
  factory Medal.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory Medal.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  Medal clone() => Medal()..mergeFromMessage(this);
  @override
  Medal copyWith(void Function(Medal) updates) => super.copyWith((message) => updates(message as Medal)) as Medal;
  @override
  BuilderInfo get info_ => _i;
  @override
  Medal createEmptyInstance() => create();
  static Medal create() => Medal._();
  static PbList<Medal> createRepeated() => PbList<Medal>();
  static Medal? _defaultInstance;
  static Medal getDefault() => _defaultInstance ??= create()..freeze();

  /// 勋章 ID
  Int64 get id => getField(1) as Int64;
  set id(Int64 v) => setField(1, v);
  bool hasId() => hasField(1);
  void clearId() => clearField(1);
  /// 勋章名称
  String get name => getField(2) as String;
  set name(String v) => setField(2, v);
  bool hasName() => hasField(2);
  void clearName() => clearField(2);
  String get desc => getField(3) as String;
  set desc(String v) => setField(3, v);
  bool hasDesc() => hasField(3);
  void clearDesc() => clearField(3);
  String get imageUrl => getField(4) as String;
  set imageUrl(String v) => setField(4, v);
  bool hasImageUrl() => hasField(4);
  void clearImageUrl() => clearField(4);
  /// 勋章顺序
  Int64 get sort => getField(5) as Int64;
  set sort(Int64 v) => setField(5, v);
  bool hasSort() => hasField(5);
  void clearSort() => clearField(5);
}

/// 备注信息
class UserRemarks extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('UserRemarks', createEmptyInstance: create)
    ..aOS(1, 'name', protoName: 'name')
    ..aOS(2, 'phone', protoName: 'phone')
    ..aOS(3, 'other', protoName: 'other')
    ..hasRequiredFields = false;

  UserRemarks._() : super();
  factory UserRemarks() => UserRemarks._();
  factory UserRemarks.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory UserRemarks.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  UserRemarks clone() => UserRemarks()..mergeFromMessage(this);
  @override
  UserRemarks copyWith(void Function(UserRemarks) updates) => super.copyWith((message) => updates(message as UserRemarks)) as UserRemarks;
  @override
  BuilderInfo get info_ => _i;
  @override
  UserRemarks createEmptyInstance() => create();
  static UserRemarks create() => UserRemarks._();
  static PbList<UserRemarks> createRepeated() => PbList<UserRemarks>();
  static UserRemarks? _defaultInstance;
  static UserRemarks getDefault() => _defaultInstance ??= create()..freeze();

  /// 备注名
  String get name => getField(1) as String;
  set name(String v) => setField(1, v);
  bool hasName() => hasField(1);
  void clearName() => clearField(1);
  /// 手机号
  String get phone => getField(2) as String;
  set phone(String v) => setField(2, v);
  bool hasPhone() => hasField(2);
  void clearPhone() => clearField(2);
  /// 其他备注（格式为 JSON）
  String get other => getField(3) as String;
  set other(String v) => setField(3, v);
  bool hasOther() => hasField(3);
  void clearOther() => clearField(3);
}

/// 个人信息
class UserAttr extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('UserAttr', createEmptyInstance: create)
    ..aOS(1, 'lastLoginTimeText', protoName: 'last_login_time_text')
    ..aOS(2, 'introduction', protoName: 'introduction')
    ..aInt64(3, 'gender', protoName: 'gender')
    ..aInt64(4, 'birthday', protoName: 'birthday')
    ..aOS(5, 'province', protoName: 'province')
    ..aOS(6, 'city', protoName: 'city')
    ..aOS(7, 'district', protoName: 'district')
    ..hasRequiredFields = false;

  UserAttr._() : super();
  factory UserAttr() => UserAttr._();
  factory UserAttr.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory UserAttr.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  UserAttr clone() => UserAttr()..mergeFromMessage(this);
  @override
  UserAttr copyWith(void Function(UserAttr) updates) => super.copyWith((message) => updates(message as UserAttr)) as UserAttr;
  @override
  BuilderInfo get info_ => _i;
  @override
  UserAttr createEmptyInstance() => create();
  static UserAttr create() => UserAttr._();
  static PbList<UserAttr> createRepeated() => PbList<UserAttr>();
  static UserAttr? _defaultInstance;
  static UserAttr getDefault() => _defaultInstance ??= create()..freeze();

  /// 该用户上次活跃时间
  String get lastLoginTimeText => getField(1) as String;
  set lastLoginTimeText(String v) => setField(1, v);
  bool hasLastLoginTimeText() => hasField(1);
  void clearLastLoginTimeText() => clearField(1);
  /// 简介
  String get introduction => getField(2) as String;
  set introduction(String v) => setField(2, v);
  bool hasIntroduction() => hasField(2);
  void clearIntroduction() => clearField(2);
  /// 性别: 1-男，2-女，3-其他
  Int64 get gender => getField(3) as Int64;
  set gender(Int64 v) => setField(3, v);
  bool hasGender() => hasField(3);
  void clearGender() => clearField(3);
  /// 生日时间戳
  Int64 get birthday => getField(4) as Int64;
  set birthday(Int64 v) => setField(4, v);
  bool hasBirthday() => hasField(4);
  void clearBirthday() => clearField(4);
  String get province => getField(5) as String;
  set province(String v) => setField(5, v);
  bool hasProvince() => hasField(5);
  void clearProvince() => clearField(5);
  /// 城市
  String get city => getField(6) as String;
  set city(String v) => setField(6, v);
  bool hasCity() => hasField(6);
  void clearCity() => clearField(6);
  /// 地区
  String get district => getField(7) as String;
  set district(String v) => setField(7, v);
  bool hasDistrict() => hasField(7);
  void clearDistrict() => clearField(7);
}

/// 通用状态响应
class ThinResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('ThinResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..hasRequiredFields = false;

  ThinResponse._() : super();
  factory ThinResponse() => ThinResponse._();
  factory ThinResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ThinResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  ThinResponse clone() => ThinResponse()..mergeFromMessage(this);
  @override
  ThinResponse copyWith(void Function(ThinResponse) updates) => super.copyWith((message) => updates(message as ThinResponse)) as ThinResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  ThinResponse createEmptyInstance() => create();
  static ThinResponse create() => ThinResponse._();
  static PbList<ThinResponse> createRepeated() => PbList<ThinResponse>();
  static ThinResponse? _defaultInstance;
  static ThinResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
}

/// 消息内容
class Content extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('Content', createEmptyInstance: create)
    ..aOS(1, 'text', protoName: 'text')
    ..aOS(2, 'buttons', protoName: 'buttons')
    ..aOS(3, 'imageUrl', protoName: 'image_url')
    ..aOS(4, 'fileName', protoName: 'file_name')
    ..aOS(5, 'fileUrl', protoName: 'file_url')
    ..p<String>(6, 'at', PbFieldType.PS, protoName: 'at')
    ..aOS(7, 'formJson', protoName: 'form_json')
    ..aOS(8, 'parent', protoName: 'parent')
    ..aOS(9, 'imageName', protoName: 'image_name')
    ..aOS(10, 'postId', protoName: 'post_id')
    ..aOS(11, 'postTitle', protoName: 'post_title')
    ..aOS(12, 'postContent', protoName: 'post_content')
    ..aOS(13, 'postContentType', protoName: 'post_content_type')
    ..p<String>(14, 'postImageUrl', PbFieldType.PS, protoName: 'post_image_url')
    ..aOS(15, 'expressionId', protoName: 'expression_id')
    ..aOS(16, 'parentImgUrl', protoName: 'parent_img_url')
    ..aOS(17, 'parentImgName', protoName: 'parent_img_name')
    ..aInt64(18, 'fileSize', protoName: 'file_size')
    ..aOS(19, 'videoUrl', protoName: 'video_url')
    ..aInt64(20, 'videoDuration', protoName: 'video_duration')
    ..aOS(21, 'audioUrl', protoName: 'audio_url')
    ..aInt64(22, 'audioDuration', protoName: 'audio_duration')
    ..aOS(23, 'parentVideoUrl', protoName: 'parent_video_url')
    ..aInt64(24, 'parentVideoDuration', protoName: 'parent_video_duration')
    ..aInt64(25, 'stickerId', protoName: 'sticker_id')
    ..aInt64(26, 'stickerPackId', protoName: 'sticker_pack_id')
    ..aOS(27, 'liveJoinToken', protoName: 'live_join_token')
    ..p<String>(28, 'liveInviteUserIds', PbFieldType.PS, protoName: 'live_invite_user_ids')
    ..aOS(29, 'liveType', protoName: 'live_type')
    ..aInt64(30, 'liveDuration', protoName: 'live_duration')
    ..aInt64(31, 'liveStatus', protoName: 'live_status')
    ..aOS(32, 'liveStatusText', protoName: 'live_status_text')
    ..aInt64(33, 'imageWidth', protoName: 'image_width')
    ..aInt64(34, 'imageHeight', protoName: 'image_height')
    ..aOS(35, 'menu', protoName: 'menu')
    ..aOS(36, 'llmParams', protoName: 'llm_params')
    ..aOS(37, 'tip', protoName: 'tip')
    ..hasRequiredFields = false;

  Content._() : super();
  factory Content() => Content._();
  factory Content.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory Content.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  Content clone() => Content()..mergeFromMessage(this);
  @override
  Content copyWith(void Function(Content) updates) => super.copyWith((message) => updates(message as Content)) as Content;
  @override
  BuilderInfo get info_ => _i;
  @override
  Content createEmptyInstance() => create();
  static Content create() => Content._();
  static PbList<Content> createRepeated() => PbList<Content>();
  static Content? _defaultInstance;
  static Content getDefault() => _defaultInstance ??= create()..freeze();

  /// 信息文本
  String get text => getField(1) as String;
  set text(String v) => setField(1, v);
  bool hasText() => hasField(1);
  void clearText() => clearField(1);
  /// 按钮
  String get buttons => getField(2) as String;
  set buttons(String v) => setField(2, v);
  bool hasButtons() => hasField(2);
  void clearButtons() => clearField(2);
  /// 图片 URL
  String get imageUrl => getField(3) as String;
  set imageUrl(String v) => setField(3, v);
  bool hasImageUrl() => hasField(3);
  void clearImageUrl() => clearField(3);
  /// 欲发送文件名称
  String get fileName => getField(4) as String;
  set fileName(String v) => setField(4, v);
  bool hasFileName() => hasField(4);
  void clearFileName() => clearField(4);
  /// 欲发送文件 URL
  String get fileUrl => getField(5) as String;
  set fileUrl(String v) => setField(5, v);
  bool hasFileUrl() => hasField(5);
  void clearFileUrl() => clearField(5);
  /// @对象 ID ,可以填写多个
  List<String> get at => getField(6) as List<String>;
  /// 表单消息
  String get formJson => getField(7) as String;
  set formJson(String v) => setField(7, v);
  bool hasFormJson() => hasField(7);
  void clearFormJson() => clearField(7);
  /// 引用信息文本
  String get parent => getField(8) as String;
  set parent(String v) => setField(8, v);
  bool hasParent() => hasField(8);
  void clearParent() => clearField(8);
  /// 欲发送图片 key/url(expression/abcdef.jpg)
  String get imageName => getField(9) as String;
  set imageName(String v) => setField(9, v);
  bool hasImageName() => hasField(9);
  void clearImageName() => clearField(9);
  /// 文章ID
  String get postId => getField(10) as String;
  set postId(String v) => setField(10, v);
  bool hasPostId() => hasField(10);
  void clearPostId() => clearField(10);
  /// 文章标题
  String get postTitle => getField(11) as String;
  set postTitle(String v) => setField(11, v);
  bool hasPostTitle() => hasField(11);
  void clearPostTitle() => clearField(11);
  /// 文章内容
  String get postContent => getField(12) as String;
  set postContent(String v) => setField(12, v);
  bool hasPostContent() => hasField(12);
  void clearPostContent() => clearField(12);
  /// 文章类型: 1-文本,2-Markdown
  String get postContentType => getField(13) as String;
  set postContentType(String v) => setField(13, v);
  bool hasPostContentType() => hasField(13);
  void clearPostContentType() => clearField(13);
  /// 文章图片
  List<String> get postImageUrl => getField(14) as List<String>;
  /// 个人表情ID(不知道为啥为STR)
  String get expressionId => getField(15) as String;
  set expressionId(String v) => setField(15, v);
  bool hasExpressionId() => hasField(15);
  void clearExpressionId() => clearField(15);
  /// 引用图片直链,https://...
  String get parentImgUrl => getField(16) as String;
  set parentImgUrl(String v) => setField(16, v);
  bool hasParentImgUrl() => hasField(16);
  void clearParentImgUrl() => clearField(16);
  /// 引用图片文件名称
  String get parentImgName => getField(17) as String;
  set parentImgName(String v) => setField(17, v);
  bool hasParentImgName() => hasField(17);
  void clearParentImgName() => clearField(17);
  /// 欲发送文件大小
  Int64 get fileSize => getField(18) as Int64;
  set fileSize(Int64 v) => setField(18, v);
  bool hasFileSize() => hasField(18);
  void clearFileSize() => clearField(18);
  /// 欲发送视频 key/url(123.mp4),也是视频 URL
  String get videoUrl => getField(19) as String;
  set videoUrl(String v) => setField(19, v);
  bool hasVideoUrl() => hasField(19);
  void clearVideoUrl() => clearField(19);
  /// 视频时长
  Int64 get videoDuration => getField(20) as Int64;
  set videoDuration(Int64 v) => setField(20, v);
  bool hasVideoDuration() => hasField(20);
  void clearVideoDuration() => clearField(20);
  /// 语音 key/url(123.m4a)
  String get audioUrl => getField(21) as String;
  set audioUrl(String v) => setField(21, v);
  bool hasAudioUrl() => hasField(21);
  void clearAudioUrl() => clearField(21);
  /// 语音时长(单位秒)
  Int64 get audioDuration => getField(22) as Int64;
  set audioDuration(Int64 v) => setField(22, v);
  bool hasAudioDuration() => hasField(22);
  void clearAudioDuration() => clearField(22);
  /// 引用视频直链,https://...
  String get parentVideoUrl => getField(23) as String;
  set parentVideoUrl(String v) => setField(23, v);
  bool hasParentVideoUrl() => hasField(23);
  void clearParentVideoUrl() => clearField(23);
  /// 引用视频时长
  Int64 get parentVideoDuration => getField(24) as Int64;
  set parentVideoDuration(Int64 v) => setField(24, v);
  bool hasParentVideoDuration() => hasField(24);
  void clearParentVideoDuration() => clearField(24);
  /// 表情 ID
  Int64 get stickerId => getField(25) as Int64;
  set stickerId(Int64 v) => setField(25, v);
  bool hasStickerId() => hasField(25);
  void clearStickerId() => clearField(25);
  /// 表情包 ID
  Int64 get stickerPackId => getField(26) as Int64;
  set stickerPackId(Int64 v) => setField(26, v);
  bool hasStickerPackId() => hasField(26);
  void clearStickerPackId() => clearField(26);
  String get liveJoinToken => getField(27) as String;
  set liveJoinToken(String v) => setField(27, v);
  bool hasLiveJoinToken() => hasField(27);
  void clearLiveJoinToken() => clearField(27);
  List<String> get liveInviteUserIds => getField(28) as List<String>;
  /// 语音房间发送显示信息的文本
  String get liveType => getField(29) as String;
  set liveType(String v) => setField(29, v);
  bool hasLiveType() => hasField(29);
  void clearLiveType() => clearField(29);
  Int64 get liveDuration => getField(30) as Int64;
  set liveDuration(Int64 v) => setField(30, v);
  bool hasLiveDuration() => hasField(30);
  void clearLiveDuration() => clearField(30);
  Int64 get liveStatus => getField(31) as Int64;
  set liveStatus(Int64 v) => setField(31, v);
  bool hasLiveStatus() => hasField(31);
  void clearLiveStatus() => clearField(31);
  /// 语音通话状态文字
  String get liveStatusText => getField(32) as String;
  set liveStatusText(String v) => setField(32, v);
  bool hasLiveStatusText() => hasField(32);
  void clearLiveStatusText() => clearField(32);
  /// 图片的宽度
  Int64 get imageWidth => getField(33) as Int64;
  set imageWidth(Int64 v) => setField(33, v);
  bool hasImageWidth() => hasField(33);
  void clearImageWidth() => clearField(33);
  /// 图片的高度
  Int64 get imageHeight => getField(34) as Int64;
  set imageHeight(Int64 v) => setField(34, v);
  bool hasImageHeight() => hasField(34);
  void clearImageHeight() => clearField(34);
  String get menu => getField(35) as String;
  set menu(String v) => setField(35, v);
  bool hasMenu() => hasField(35);
  void clearMenu() => clearField(35);
  String get llmParams => getField(36) as String;
  set llmParams(String v) => setField(36, v);
  bool hasLlmParams() => hasField(36);
  void clearLlmParams() => clearField(36);
  /// 提示信息
  String get tip => getField(37) as String;
  set tip(String v) => setField(37, v);
  bool hasTip() => hasField(37);
  void clearTip() => clearField(37);
}

/// 标签
class TagGroup extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('TagGroup', createEmptyInstance: create)
    ..aInt64(1, 'id', protoName: 'id')
    ..aOS(2, 'groupId', protoName: 'group_id')
    ..aOS(3, 'tag', protoName: 'tag')
    ..aOS(4, 'color', protoName: 'color')
    ..hasRequiredFields = false;

  TagGroup._() : super();
  factory TagGroup() => TagGroup._();
  factory TagGroup.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory TagGroup.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  TagGroup clone() => TagGroup()..mergeFromMessage(this);
  @override
  TagGroup copyWith(void Function(TagGroup) updates) => super.copyWith((message) => updates(message as TagGroup)) as TagGroup;
  @override
  BuilderInfo get info_ => _i;
  @override
  TagGroup createEmptyInstance() => create();
  static TagGroup create() => TagGroup._();
  static PbList<TagGroup> createRepeated() => PbList<TagGroup>();
  static TagGroup? _defaultInstance;
  static TagGroup getDefault() => _defaultInstance ??= create()..freeze();

  /// 标签 ID
  Int64 get id => getField(1) as Int64;
  set id(Int64 v) => setField(1, v);
  bool hasId() => hasField(1);
  void clearId() => clearField(1);
  /// 标签所属群聊 ID
  String get groupId => getField(2) as String;
  set groupId(String v) => setField(2, v);
  bool hasGroupId() => hasField(2);
  void clearGroupId() => clearField(2);
  String get tag => getField(3) as String;
  set tag(String v) => setField(3, v);
  bool hasTag() => hasField(3);
  void clearTag() => clearField(3);
  String get color => getField(4) as String;
  set color(String v) => setField(4, v);
  bool hasColor() => hasField(4);
  void clearColor() => clearField(4);
}

/// 看板数据（对应 WS cmd: bot_board_message, bot_board_message_dismiss）
class BotBoardMessage extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('BotBoardMessage', createEmptyInstance: create)
    ..aOS(1, 'botId', protoName: 'bot_id')
    ..aOS(2, 'chatId', protoName: 'chat_id')
    ..a<ChatType>(3, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOS(4, 'content', protoName: 'content')
    ..a<BotBoardContentType>(5, 'contentType', PbFieldType.OE, defaultOrMaker: BotBoardContentType.BOT_BOARD_CONTENT_TYPE_UNKNOWN, valueOf: BotBoardContentType.valueOf, enumValues: BotBoardContentType.values, protoName: 'content_type')
    ..aInt64(6, 'sendTime', protoName: 'send_time')
    ..aOS(7, 'botNickname', protoName: 'bot_nickname')
    ..hasRequiredFields = false;

  BotBoardMessage._() : super();
  factory BotBoardMessage() => BotBoardMessage._();
  factory BotBoardMessage.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory BotBoardMessage.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  BotBoardMessage clone() => BotBoardMessage()..mergeFromMessage(this);
  @override
  BotBoardMessage copyWith(void Function(BotBoardMessage) updates) => super.copyWith((message) => updates(message as BotBoardMessage)) as BotBoardMessage;
  @override
  BuilderInfo get info_ => _i;
  @override
  BotBoardMessage createEmptyInstance() => create();
  static BotBoardMessage create() => BotBoardMessage._();
  static PbList<BotBoardMessage> createRepeated() => PbList<BotBoardMessage>();
  static BotBoardMessage? _defaultInstance;
  static BotBoardMessage getDefault() => _defaultInstance ??= create()..freeze();

  /// 机器人 ID
  String get botId => getField(1) as String;
  set botId(String v) => setField(1, v);
  bool hasBotId() => hasField(1);
  void clearBotId() => clearField(1);
  /// 对象 ID
  String get chatId => getField(2) as String;
  set chatId(String v) => setField(2, v);
  bool hasChatId() => hasField(2);
  void clearChatId() => clearField(2);
  /// 对象类别
  ChatType get chatType => getField(3) as ChatType;
  set chatType(ChatType v) => setField(3, v);
  bool hasChatType() => hasField(3);
  void clearChatType() => clearField(3);
  /// 看板内容
  String get content => getField(4) as String;
  set content(String v) => setField(4, v);
  bool hasContent() => hasField(4);
  void clearContent() => clearField(4);
  /// 看板内容类别
  BotBoardContentType get contentType => getField(5) as BotBoardContentType;
  set contentType(BotBoardContentType v) => setField(5, v);
  bool hasContentType() => hasField(5);
  void clearContentType() => clearField(5);
  /// 最后更新时间戳
  Int64 get sendTime => getField(6) as Int64;
  set sendTime(Int64 v) => setField(6, v);
  bool hasSendTime() => hasField(6);
  void clearSendTime() => clearField(6);
  /// 设置看板机器人名称
  String get botNickname => getField(7) as String;
  set botNickname(String v) => setField(7, v);
  bool hasBotNickname() => hasField(7);
  void clearBotNickname() => clearField(7);
}

/// 机器人信息
class Bot extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('Bot', createEmptyInstance: create)
    ..aOS(1, 'botId', protoName: 'bot_id')
    ..aOS(2, 'botName', protoName: 'bot_name')
    ..aInt64(3, 'botNameId', protoName: 'bot_name_id')
    ..aOS(4, 'botAvatar', protoName: 'bot_avatar')
    ..aInt64(5, 'botAvatarId', protoName: 'bot_avatar_id')
    ..aOS(6, 'botDescription', protoName: 'bot_description')
    ..aOS(7, 'createBy', protoName: 'create_by')
    ..aInt64(8, 'createTime', protoName: 'create_time')
    ..aInt64(9, 'headcount', protoName: 'headcount')
    ..a<int>(10, 'private', PbFieldType.O3, protoName: 'private')
    ..aInt64(11, 'isStop', protoName: 'is_stop')
    ..aOS(12, 'settingJson', protoName: 'setting_json')
    ..aInt64(13, 'alwaysAgree', protoName: 'always_agree')
    ..a<BotType>(14, 'type', PbFieldType.OE, defaultOrMaker: BotType.BOT_TYPE_NORMAL, valueOf: BotType.valueOf, enumValues: BotType.values, protoName: 'type')
    ..a<int>(15, 'noNotify', PbFieldType.O3, protoName: 'no_notify')
    ..aInt64(16, 'banId', protoName: 'ban_id')
    ..aInt64(17, 'banEndTime', protoName: 'ban_end_time')
    ..aInt64(18, 'isSticky', protoName: 'is_sticky')
    ..aInt64(19, 'delFlag', protoName: 'del_flag')
    ..aInt64(20, 'groupLimit', protoName: 'group_limit')
    ..aInt64(21, 'isBigModel', protoName: 'is_big_model')
    ..aOS(22, 'banReason', protoName: 'ban_reason')
    ..hasRequiredFields = false;

  Bot._() : super();
  factory Bot() => Bot._();
  factory Bot.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory Bot.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  Bot clone() => Bot()..mergeFromMessage(this);
  @override
  Bot copyWith(void Function(Bot) updates) => super.copyWith((message) => updates(message as Bot)) as Bot;
  @override
  BuilderInfo get info_ => _i;
  @override
  Bot createEmptyInstance() => create();
  static Bot create() => Bot._();
  static PbList<Bot> createRepeated() => PbList<Bot>();
  static Bot? _defaultInstance;
  static Bot getDefault() => _defaultInstance ??= create()..freeze();

  /// 机器人 ID
  String get botId => getField(1) as String;
  set botId(String v) => setField(1, v);
  bool hasBotId() => hasField(1);
  void clearBotId() => clearField(1);
  /// 机器人名称
  String get botName => getField(2) as String;
  set botName(String v) => setField(2, v);
  bool hasBotName() => hasField(2);
  void clearBotName() => clearField(2);
  /// 机器人名称 ID
  Int64 get botNameId => getField(3) as Int64;
  set botNameId(Int64 v) => setField(3, v);
  bool hasBotNameId() => hasField(3);
  void clearBotNameId() => clearField(3);
  /// 机器人头像 URL
  String get botAvatar => getField(4) as String;
  set botAvatar(String v) => setField(4, v);
  bool hasBotAvatar() => hasField(4);
  void clearBotAvatar() => clearField(4);
  /// 机器人头像 ID
  Int64 get botAvatarId => getField(5) as Int64;
  set botAvatarId(Int64 v) => setField(5, v);
  bool hasBotAvatarId() => hasField(5);
  void clearBotAvatarId() => clearField(5);
  /// 机器人介绍
  String get botDescription => getField(6) as String;
  set botDescription(String v) => setField(6, v);
  bool hasBotDescription() => hasField(6);
  void clearBotDescription() => clearField(6);
  /// 机器人创建者 ID
  String get createBy => getField(7) as String;
  set createBy(String v) => setField(7, v);
  bool hasCreateBy() => hasField(7);
  void clearCreateBy() => clearField(7);
  /// 机器人创建时间戳
  Int64 get createTime => getField(8) as Int64;
  set createTime(Int64 v) => setField(8, v);
  bool hasCreateTime() => hasField(8);
  void clearCreateTime() => clearField(8);
  /// 使用人数
  Int64 get headcount => getField(9) as Int64;
  set headcount(Int64 v) => setField(9, v);
  bool hasHeadcount() => hasField(9);
  void clearHeadcount() => clearField(9);
  /// 是否为私有: 0-公开，1-私有
  int get private => getField(10) as int;
  set private(int v) => setField(10, v);
  bool hasPrivate() => hasField(10);
  void clearPrivate() => clearField(10);
  /// 是否停用: 0-启用，1-停用
  Int64 get isStop => getField(11) as Int64;
  set isStop(Int64 v) => setField(11, v);
  bool hasIsStop() => hasField(11);
  void clearIsStop() => clearField(11);
  String get settingJson => getField(12) as String;
  set settingJson(String v) => setField(12, v);
  bool hasSettingJson() => hasField(12);
  void clearSettingJson() => clearField(12);
  /// 自动进群: 0-不自动进群，1-自动进群
  Int64 get alwaysAgree => getField(13) as Int64;
  set alwaysAgree(Int64 v) => setField(13, v);
  bool hasAlwaysAgree() => hasField(13);
  void clearAlwaysAgree() => clearField(13);
  BotType get type => getField(14) as BotType;
  set type(BotType v) => setField(14, v);
  bool hasType() => hasField(14);
  void clearType() => clearField(14);
  /// 免打扰: 0-不免打扰，1-免打扰
  int get noNotify => getField(15) as int;
  set noNotify(int v) => setField(15, v);
  bool hasNoNotify() => hasField(15);
  void clearNoNotify() => clearField(15);
  /// 封禁 ID
  Int64 get banId => getField(16) as Int64;
  set banId(Int64 v) => setField(16, v);
  bool hasBanId() => hasField(16);
  void clearBanId() => clearField(16);
  /// 封禁截至时间,时区 UTC+8
  Int64 get banEndTime => getField(17) as Int64;
  set banEndTime(Int64 v) => setField(17, v);
  bool hasBanEndTime() => hasField(17);
  void clearBanEndTime() => clearField(17);
  /// 置顶: 0-未置顶，1-已置顶
  Int64 get isSticky => getField(18) as Int64;
  set isSticky(Int64 v) => setField(18, v);
  bool hasIsSticky() => hasField(18);
  void clearIsSticky() => clearField(18);
  /// 是否删除,客户端会显示个已删除的标
  Int64 get delFlag => getField(19) as Int64;
  set delFlag(Int64 v) => setField(19, v);
  bool hasDelFlag() => hasField(19);
  void clearDelFlag() => clearField(19);
  /// 限制进群: 0-允许进群，1-限制进群
  Int64 get groupLimit => getField(20) as Int64;
  set groupLimit(Int64 v) => setField(20, v);
  bool hasGroupLimit() => hasField(20);
  void clearGroupLimit() => clearField(20);
  Int64 get isBigModel => getField(21) as Int64;
  set isBigModel(Int64 v) => setField(21, v);
  bool hasIsBigModel() => hasField(21);
  void clearIsBigModel() => clearField(21);
  /// 封禁原因
  String get banReason => getField(22) as String;
  set banReason(String v) => setField(22, v);
  bool hasBanReason() => hasField(22);
  void clearBanReason() => clearField(22);
}

/// 群聊数据
class Group extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('Group', createEmptyInstance: create)
    ..aOS(1, 'groupId', protoName: 'group_id')
    ..aOS(2, 'name', protoName: 'name')
    ..aOS(3, 'avatarUrl', protoName: 'avatar_url')
    ..aInt64(4, 'avatarId', protoName: 'avatar_id')
    ..aOS(5, 'introduction', protoName: 'introduction')
    ..aInt64(6, 'headcount', protoName: 'headcount')
    ..aOS(7, 'createBy', protoName: 'create_by')
    ..aInt64(8, 'alwaysAgree', protoName: 'always_agree')
    ..aInt64(9, 'myLevel', protoName: 'my_level')
    ..aInt64(10, 'readHistory', protoName: 'read_history')
    ..aOS(11, 'category', protoName: 'category')
    ..aInt64(12, 'categoryId', protoName: 'category_id')
    ..a<int>(13, 'private', PbFieldType.O3, protoName: 'private')
    ..a<int>(14, 'noNotify', PbFieldType.O3, protoName: 'no_notify')
    ..aInt64(15, 'baId', protoName: 'ba_id')
    ..aOS(16, 'baName', protoName: 'ba_name')
    ..aInt64(17, 'banId', protoName: 'ban_id')
    ..aInt64(18, 'banEndTime', protoName: 'ban_end_time')
    ..aInt64(19, 'isSticky', protoName: 'is_sticky')
    ..p<String>(20, 'admins', PbFieldType.PS, protoName: 'admins')
    ..aInt64(21, 'gag', protoName: 'gag')
    ..aOS(22, 'msgTypeLimit', protoName: 'msg_type_limit')
    ..aOS(23, 'masterId', protoName: 'master_id')
    ..aInt64(24, 'isRecommend', protoName: 'is_recommend')
    ..aInt64(25, 'isGagging', protoName: 'is_gagging')
    ..p<String>(26, 'tags', PbFieldType.PS, protoName: 'tags')
    ..pc<TagGroup>(27, 'tagGroups', PbFieldType.PM, subBuilder: TagGroup.create, protoName: 'tag_groups')
    ..aOS(28, 'myGroupNickname', protoName: 'my_group_nickname')
    ..aOS(29, 'keyword', protoName: 'keyword')
    ..aInt64(30, 'hideMember', protoName: 'hide_member')
    ..aInt64(31, 'blockFriends', protoName: 'block_friends')
    ..aInt64(32, 'autoDeleteMessage', protoName: 'auto_delete_message')
    ..aInt64(33, 'stopMemberUploadGroupFile', protoName: 'stop_member_upload_group_file')
    ..aOS(34, 'banReason', protoName: 'ban_reason')
    ..hasRequiredFields = false;

  Group._() : super();
  factory Group() => Group._();
  factory Group.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory Group.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  Group clone() => Group()..mergeFromMessage(this);
  @override
  Group copyWith(void Function(Group) updates) => super.copyWith((message) => updates(message as Group)) as Group;
  @override
  BuilderInfo get info_ => _i;
  @override
  Group createEmptyInstance() => create();
  static Group create() => Group._();
  static PbList<Group> createRepeated() => PbList<Group>();
  static Group? _defaultInstance;
  static Group getDefault() => _defaultInstance ??= create()..freeze();

  String get groupId => getField(1) as String;
  set groupId(String v) => setField(1, v);
  bool hasGroupId() => hasField(1);
  void clearGroupId() => clearField(1);
  String get name => getField(2) as String;
  set name(String v) => setField(2, v);
  bool hasName() => hasField(2);
  void clearName() => clearField(2);
  String get avatarUrl => getField(3) as String;
  set avatarUrl(String v) => setField(3, v);
  bool hasAvatarUrl() => hasField(3);
  void clearAvatarUrl() => clearField(3);
  /// 头像 ID
  Int64 get avatarId => getField(4) as Int64;
  set avatarId(Int64 v) => setField(4, v);
  bool hasAvatarId() => hasField(4);
  void clearAvatarId() => clearField(4);
  String get introduction => getField(5) as String;
  set introduction(String v) => setField(5, v);
  bool hasIntroduction() => hasField(5);
  void clearIntroduction() => clearField(5);
  /// 群人数
  Int64 get headcount => getField(6) as Int64;
  set headcount(Int64 v) => setField(6, v);
  bool hasHeadcount() => hasField(6);
  void clearHeadcount() => clearField(6);
  /// 创建者
  String get createBy => getField(7) as String;
  set createBy(String v) => setField(7, v);
  bool hasCreateBy() => hasField(7);
  void clearCreateBy() => clearField(7);
  /// 进群免审核
  Int64 get alwaysAgree => getField(8) as Int64;
  set alwaysAgree(Int64 v) => setField(8, v);
  bool hasAlwaysAgree() => hasField(8);
  void clearAlwaysAgree() => clearField(8);
  /// 权限等级
  Int64 get myLevel => getField(9) as Int64;
  set myLevel(Int64 v) => setField(9, v);
  bool hasMyLevel() => hasField(9);
  void clearMyLevel() => clearField(9);
  /// 历史消息
  Int64 get readHistory => getField(10) as Int64;
  set readHistory(Int64 v) => setField(10, v);
  bool hasReadHistory() => hasField(10);
  void clearReadHistory() => clearField(10);
  /// 分类名
  String get category => getField(11) as String;
  set category(String v) => setField(11, v);
  bool hasCategory() => hasField(11);
  void clearCategory() => clearField(11);
  /// 分类 ID
  Int64 get categoryId => getField(12) as Int64;
  set categoryId(Int64 v) => setField(12, v);
  bool hasCategoryId() => hasField(12);
  void clearCategoryId() => clearField(12);
  /// 是否为私有群聊
  int get private => getField(13) as int;
  set private(int v) => setField(13, v);
  bool hasPrivate() => hasField(13);
  void clearPrivate() => clearField(13);
  /// 免打扰
  int get noNotify => getField(14) as int;
  set noNotify(int v) => setField(14, v);
  bool hasNoNotify() => hasField(14);
  void clearNoNotify() => clearField(14);
  /// 加入的社区 ID
  Int64 get baId => getField(15) as Int64;
  set baId(Int64 v) => setField(15, v);
  bool hasBaId() => hasField(15);
  void clearBaId() => clearField(15);
  /// 加入的社区名
  String get baName => getField(16) as String;
  set baName(String v) => setField(16, v);
  bool hasBaName() => hasField(16);
  void clearBaName() => clearField(16);
  /// 封禁 ID
  Int64 get banId => getField(17) as Int64;
  set banId(Int64 v) => setField(17, v);
  bool hasBanId() => hasField(17);
  void clearBanId() => clearField(17);
  /// 群聊解禁时间戳,永久无此项,时区 Asia/Shanghai
  Int64 get banEndTime => getField(18) as Int64;
  set banEndTime(Int64 v) => setField(18, v);
  bool hasBanEndTime() => hasField(18);
  void clearBanEndTime() => clearField(18);
  /// 会话置顶
  Int64 get isSticky => getField(19) as Int64;
  set isSticky(Int64 v) => setField(19, v);
  bool hasIsSticky() => hasField(19);
  void clearIsSticky() => clearField(19);
  /// 管理员列表
  List<String> get admins => getField(20) as List<String>;
  /// 禁言截止时间,时区 UTC+8,永久禁言为 -1
  Int64 get gag => getField(21) as Int64;
  set gag(Int64 v) => setField(21, v);
  bool hasGag() => hasField(21);
  void clearGag() => clearField(21);
  /// 被限制的消息类型,例如 1,2,3
  String get msgTypeLimit => getField(22) as String;
  set msgTypeLimit(String v) => setField(22, v);
  bool hasMsgTypeLimit() => hasField(22);
  void clearMsgTypeLimit() => clearField(22);
  /// 群主
  String get masterId => getField(23) as String;
  set masterId(String v) => setField(23, v);
  bool hasMasterId() => hasField(23);
  void clearMasterId() => clearField(23);
  /// 是否加入群推荐
  Int64 get isRecommend => getField(24) as Int64;
  set isRecommend(Int64 v) => setField(24, v);
  bool hasIsRecommend() => hasField(24);
  void clearIsRecommend() => clearField(24);
  /// 是否被禁言
  Int64 get isGagging => getField(25) as Int64;
  set isGagging(Int64 v) => setField(25, v);
  bool hasIsGagging() => hasField(25);
  void clearIsGagging() => clearField(25);
  /// 标签(旧版)
  List<String> get tags => getField(26) as List<String>;
  List<TagGroup> get tagGroups => getField(27) as List<TagGroup>;
  /// 我的群昵称
  String get myGroupNickname => getField(28) as String;
  set myGroupNickname(String v) => setField(28, v);
  bool hasMyGroupNickname() => hasField(28);
  void clearMyGroupNickname() => clearField(28);
  /// 群口令
  String get keyword => getField(29) as String;
  set keyword(String v) => setField(29, v);
  bool hasKeyword() => hasField(29);
  void clearKeyword() => clearField(29);
  /// 隐藏群成员（开启时为 1）
  Int64 get hideMember => getField(30) as Int64;
  set hideMember(Int64 v) => setField(30, v);
  bool hasHideMember() => hasField(30);
  void clearHideMember() => clearField(30);
  /// 禁止群成员互相加好友。注：未上线功能
  Int64 get blockFriends => getField(31) as Int64;
  set blockFriends(Int64 v) => setField(31, v);
  bool hasBlockFriends() => hasField(31);
  void clearBlockFriends() => clearField(31);
  /// 消息自动销毁时间
  Int64 get autoDeleteMessage => getField(32) as Int64;
  set autoDeleteMessage(Int64 v) => setField(32, v);
  bool hasAutoDeleteMessage() => hasField(32);
  void clearAutoDeleteMessage() => clearField(32);
  /// 禁止群成员上传文件到群云盘（开启时为 1）
  Int64 get stopMemberUploadGroupFile => getField(33) as Int64;
  set stopMemberUploadGroupFile(Int64 v) => setField(33, v);
  bool hasStopMemberUploadGroupFile() => hasField(33);
  void clearStopMemberUploadGroupFile() => clearField(33);
  /// 封禁原因
  String get banReason => getField(34) as String;
  set banReason(String v) => setField(34, v);
  bool hasBanReason() => hasField(34);
  void clearBanReason() => clearField(34);
}

/// Sender 发送者信息
class Sender extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('Sender', createEmptyInstance: create)
    ..aOS(1, 'senderId', protoName: 'sender_id')
    ..a<SenderType>(2, 'senderType', PbFieldType.OE, defaultOrMaker: SenderType.SENDER_TYPE_UNKNOWN, valueOf: SenderType.valueOf, enumValues: SenderType.values, protoName: 'sender_type')
    ..aOS(3, 'senderNickname', protoName: 'sender_nickname')
    ..aOS(4, 'senderAvatarUrl', protoName: 'sender_avatar_url')
    ..aInt64(5, 'isVip', protoName: 'is_vip')
    ..p<String>(6, 'tags', PbFieldType.PS, protoName: 'tags')
    ..pc<TagGroup>(7, 'tagGroups', PbFieldType.PM, subBuilder: TagGroup.create, protoName: 'tag_groups')
    ..hasRequiredFields = false;

  Sender._() : super();
  factory Sender() => Sender._();
  factory Sender.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory Sender.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  Sender clone() => Sender()..mergeFromMessage(this);
  @override
  Sender copyWith(void Function(Sender) updates) => super.copyWith((message) => updates(message as Sender)) as Sender;
  @override
  BuilderInfo get info_ => _i;
  @override
  Sender createEmptyInstance() => create();
  static Sender create() => Sender._();
  static PbList<Sender> createRepeated() => PbList<Sender>();
  static Sender? _defaultInstance;
  static Sender getDefault() => _defaultInstance ??= create()..freeze();

  /// 发送者 ID
  String get senderId => getField(1) as String;
  set senderId(String v) => setField(1, v);
  bool hasSenderId() => hasField(1);
  void clearSenderId() => clearField(1);
  /// 发送者类型
  SenderType get senderType => getField(2) as SenderType;
  set senderType(SenderType v) => setField(2, v);
  bool hasSenderType() => hasField(2);
  void clearSenderType() => clearField(2);
  /// 发送者名称
  String get senderNickname => getField(3) as String;
  set senderNickname(String v) => setField(3, v);
  bool hasSenderNickname() => hasField(3);
  void clearSenderNickname() => clearField(3);
  /// 头像 URL
  String get senderAvatarUrl => getField(4) as String;
  set senderAvatarUrl(String v) => setField(4, v);
  bool hasSenderAvatarUrl() => hasField(4);
  void clearSenderAvatarUrl() => clearField(4);
  /// 是否为 VIP
  Int64 get isVip => getField(5) as Int64;
  set isVip(Int64 v) => setField(5, v);
  bool hasIsVip() => hasField(5);
  void clearIsVip() => clearField(5);
  /// 标签(旧版显示)
  List<String> get tags => getField(6) as List<String>;
  /// 标签
  List<TagGroup> get tagGroups => getField(7) as List<TagGroup>;
}

/// 命令内容
class Instruction1 extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('Instruction1', createEmptyInstance: create)
    ..aInt64(1, 'id', protoName: 'id')
    ..aOS(2, 'name', protoName: 'name')
    ..aOS(3, 'desc', protoName: 'desc')
    ..a<int>(4, 'instructionType', PbFieldType.O3, protoName: 'instruction_type')
    ..hasRequiredFields = false;

  Instruction1._() : super();
  factory Instruction1() => Instruction1._();
  factory Instruction1.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory Instruction1.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  Instruction1 clone() => Instruction1()..mergeFromMessage(this);
  @override
  Instruction1 copyWith(void Function(Instruction1) updates) => super.copyWith((message) => updates(message as Instruction1)) as Instruction1;
  @override
  BuilderInfo get info_ => _i;
  @override
  Instruction1 createEmptyInstance() => create();
  static Instruction1 create() => Instruction1._();
  static PbList<Instruction1> createRepeated() => PbList<Instruction1>();
  static Instruction1? _defaultInstance;
  static Instruction1 getDefault() => _defaultInstance ??= create()..freeze();

  /// 指令 ID
  Int64 get id => getField(1) as Int64;
  set id(Int64 v) => setField(1, v);
  bool hasId() => hasField(1);
  void clearId() => clearField(1);
  /// 指令名
  String get name => getField(2) as String;
  set name(String v) => setField(2, v);
  bool hasName() => hasField(2);
  void clearName() => clearField(2);
  String get desc => getField(3) as String;
  set desc(String v) => setField(3, v);
  bool hasDesc() => hasField(3);
  void clearDesc() => clearField(3);
  /// 指令类型（1-普通指令, 2-直发指令, 5-自定义输入指令）
  int get instructionType => getField(4) as int;
  set instructionType(int v) => setField(4, v);
  bool hasInstructionType() => hasField(4);
  void clearInstructionType() => clearField(4);
}
