// lib/proto/message.pb.dart -- Msg 相关 messages from full.proto
// Hand-written to be semantically equivalent to full.proto, using package:protobuf's
// GeneratedMessage API directly (protoc is not available in this environment).
// Field-level /// comments are carried over verbatim from the matching `//` comment
// in full.proto so the original field semantics stay documented.

import 'package:protobuf/protobuf.dart';
import 'package:fixnum/fixnum.dart';

import 'common/common.pb.dart';
import 'common/common.pbenum.dart';

/// 媒体（在 media 发送对象为，图片/音频/视频）
class MediaInfo extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('MediaInfo', createEmptyInstance: create)
    ..aOS(1, 'fileName', protoName: 'file_name')
    ..aOS(2, 'etag', protoName: 'etag')
    ..aOS(3, 'mimeType', protoName: 'mime_type')
    ..aInt64(4, 'type', protoName: 'type')
    ..aInt64(5, 'height', protoName: 'height')
    ..aInt64(6, 'width', protoName: 'width')
    ..aInt64(7, 'size', protoName: 'size')
    ..aOS(8, 'storageLocation', protoName: 'storage_location')
    ..aOS(9, 'extensionStr', protoName: 'extension_str')
    ..hasRequiredFields = false;

  MediaInfo._() : super();
  factory MediaInfo() => MediaInfo._();
  factory MediaInfo.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory MediaInfo.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  MediaInfo clone() => MediaInfo()..mergeFromMessage(this);
  @override
  MediaInfo copyWith(void Function(MediaInfo) updates) => super.copyWith((message) => updates(message as MediaInfo)) as MediaInfo;
  @override
  BuilderInfo get info_ => _i;
  @override
  MediaInfo createEmptyInstance() => create();
  static MediaInfo create() => MediaInfo._();
  static PbList<MediaInfo> createRepeated() => PbList<MediaInfo>();
  static MediaInfo? _defaultInstance;
  static MediaInfo getDefault() => _defaultInstance ??= create()..freeze();

  /// 发送对象 key (就是上传后七牛对象存储给你返回的 file_key)
  String get fileName => getField(1) as String;
  set fileName(String v) => setField(1, v);
  bool hasFileName() => hasField(1);
  void clearFileName() => clearField(1);
  /// 发送对象上传返回哈希
  String get etag => getField(2) as String;
  set etag(String v) => setField(2, v);
  bool hasEtag() => hasField(2);
  void clearEtag() => clearField(2);
  /// 发送对象类别，image/jpeg-图片，video/mp4-音频
  String get mimeType => getField(3) as String;
  set mimeType(String v) => setField(3, v);
  bool hasMimeType() => hasField(3);
  void clearMimeType() => clearField(3);
  Int64 get type => getField(4) as Int64;
  set type(Int64 v) => setField(4, v);
  bool hasType() => hasField(4);
  void clearType() => clearField(4);
  /// 图片高度
  Int64 get height => getField(5) as Int64;
  set height(Int64 v) => setField(5, v);
  bool hasHeight() => hasField(5);
  void clearHeight() => clearField(5);
  /// 图片宽度
  Int64 get width => getField(6) as Int64;
  set width(Int64 v) => setField(6, v);
  bool hasWidth() => hasField(6);
  void clearWidth() => clearField(6);
  /// 发送对象大小
  Int64 get size => getField(7) as Int64;
  set size(Int64 v) => setField(7, v);
  bool hasSize() => hasField(7);
  void clearSize() => clearField(7);
  /// 发送对象key,和1一样,据说不写会报错
  String get storageLocation => getField(8) as String;
  set storageLocation(String v) => setField(8, v);
  bool hasStorageLocation() => hasField(8);
  void clearStorageLocation() => clearField(8);
  /// 发送对象后缀名
  String get extensionStr => getField(9) as String;
  set extensionStr(String v) => setField(9, v);
  bool hasExtensionStr() => hasField(9);
  void clearExtensionStr() => clearField(9);
}

/// 发送消息
class MsgSendRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('MsgSendRequest', createEmptyInstance: create)
    ..aOM<RequestHeader>(1, 'header', subBuilder: RequestHeader.create, protoName: 'header')
    ..aOS(2, 'msgId', protoName: 'msg_id')
    ..aOS(3, 'chatId', protoName: 'chat_id')
    ..a<ChatType>(4, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOM<Content>(5, 'content', subBuilder: Content.create, protoName: 'content')
    ..a<ContentType>(6, 'contentType', PbFieldType.OE, defaultOrMaker: ContentType.CONTENT_TYPE_UNKNOWN, valueOf: ContentType.valueOf, enumValues: ContentType.values, protoName: 'content_type')
    ..aInt64(7, 'instructionId', protoName: 'instruction_id')
    ..aOS(8, 'parentId', protoName: 'parent_id')
    ..aOM<MediaInfo>(9, 'mediaInfo', subBuilder: MediaInfo.create, protoName: 'media_info')
    ..hasRequiredFields = false;

  MsgSendRequest._() : super();
  factory MsgSendRequest() => MsgSendRequest._();
  factory MsgSendRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory MsgSendRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  MsgSendRequest clone() => MsgSendRequest()..mergeFromMessage(this);
  @override
  MsgSendRequest copyWith(void Function(MsgSendRequest) updates) => super.copyWith((message) => updates(message as MsgSendRequest)) as MsgSendRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  MsgSendRequest createEmptyInstance() => create();
  static MsgSendRequest create() => MsgSendRequest._();
  static PbList<MsgSendRequest> createRepeated() => PbList<MsgSendRequest>();
  static MsgSendRequest? _defaultInstance;
  static MsgSendRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestHeader get header => getField(1) as RequestHeader;
  set header(RequestHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 信息 ID
  String get msgId => getField(2) as String;
  set msgId(String v) => setField(2, v);
  bool hasMsgId() => hasField(2);
  void clearMsgId() => clearField(2);
  /// 欲发送到的信息对象
  String get chatId => getField(3) as String;
  set chatId(String v) => setField(3, v);
  bool hasChatId() => hasField(3);
  void clearChatId() => clearField(3);
  /// 欲发送到的信息对象的类别
  ChatType get chatType => getField(4) as ChatType;
  set chatType(ChatType v) => setField(4, v);
  bool hasChatType() => hasField(4);
  void clearChatType() => clearField(4);
  /// 消息内容
  Content get content => getField(5) as Content;
  set content(Content v) => setField(5, v);
  bool hasContent() => hasField(5);
  void clearContent() => clearField(5);
  /// 消息类别
  ContentType get contentType => getField(6) as ContentType;
  set contentType(ContentType v) => setField(6, v);
  bool hasContentType() => hasField(6);
  void clearContentType() => clearField(6);
  /// 所使用命令 ID
  Int64 get instructionId => getField(7) as Int64;
  set instructionId(Int64 v) => setField(7, v);
  bool hasInstructionId() => hasField(7);
  void clearInstructionId() => clearField(7);
  /// 引用信息 ID
  String get parentId => getField(8) as String;
  set parentId(String v) => setField(8, v);
  bool hasParentId() => hasField(8);
  void clearParentId() => clearField(8);
  /// 其实没啥用,不要看这个!!!!!
  MediaInfo get mediaInfo => getField(9) as MediaInfo;
  set mediaInfo(MediaInfo v) => setField(9, v);
  bool hasMediaInfo() => hasField(9);
  void clearMediaInfo() => clearField(9);
}

/// 发送消息响应
class MsgSendResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('MsgSendResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..aInt64(2, 'sequence', protoName: 'sequence')
    ..aOS(3, 'liveJoinToken', protoName: 'live_join_token')
    ..hasRequiredFields = false;

  MsgSendResponse._() : super();
  factory MsgSendResponse() => MsgSendResponse._();
  factory MsgSendResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory MsgSendResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  MsgSendResponse clone() => MsgSendResponse()..mergeFromMessage(this);
  @override
  MsgSendResponse copyWith(void Function(MsgSendResponse) updates) => super.copyWith((message) => updates(message as MsgSendResponse)) as MsgSendResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  MsgSendResponse createEmptyInstance() => create();
  static MsgSendResponse create() => MsgSendResponse._();
  static PbList<MsgSendResponse> createRepeated() => PbList<MsgSendResponse>();
  static MsgSendResponse? _defaultInstance;
  static MsgSendResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  Int64 get sequence => getField(2) as Int64;
  set sequence(Int64 v) => setField(2, v);
  bool hasSequence() => hasField(2);
  void clearSequence() => clearField(2);
  String get liveJoinToken => getField(3) as String;
  set liveJoinToken(String v) => setField(3, v);
  bool hasLiveJoinToken() => hasField(3);
  void clearLiveJoinToken() => clearField(3);
}

/// 通过消息序列列出消息
class MsgListBySeqRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('MsgListBySeqRequest', createEmptyInstance: create)
    ..aOM<RequestHeader>(1, 'header', subBuilder: RequestHeader.create, protoName: 'header')
    ..a<int>(2, 'size', PbFieldType.O3, protoName: 'size')
    ..a<int>(3, 'sequence', PbFieldType.O3, protoName: 'sequence')
    ..a<ChatType>(4, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOS(5, 'chatId', protoName: 'chat_id')
    ..a<int>(6, 'beforeSize', PbFieldType.O3, protoName: 'before_size')
    ..a<int>(7, 'afterSize', PbFieldType.O3, protoName: 'after_size')
    ..aOS(8, 'msgId', protoName: 'msg_id')
    ..hasRequiredFields = false;

  MsgListBySeqRequest._() : super();
  factory MsgListBySeqRequest() => MsgListBySeqRequest._();
  factory MsgListBySeqRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory MsgListBySeqRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  MsgListBySeqRequest clone() => MsgListBySeqRequest()..mergeFromMessage(this);
  @override
  MsgListBySeqRequest copyWith(void Function(MsgListBySeqRequest) updates) => super.copyWith((message) => updates(message as MsgListBySeqRequest)) as MsgListBySeqRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  MsgListBySeqRequest createEmptyInstance() => create();
  static MsgListBySeqRequest create() => MsgListBySeqRequest._();
  static PbList<MsgListBySeqRequest> createRepeated() => PbList<MsgListBySeqRequest>();
  static MsgListBySeqRequest? _defaultInstance;
  static MsgListBySeqRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestHeader get header => getField(1) as RequestHeader;
  set header(RequestHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 获取消息数
  int get size => getField(2) as int;
  set size(int v) => setField(2, v);
  bool hasSize() => hasField(2);
  void clearSize() => clearField(2);
  /// 从第 N 个消息开始
  int get sequence => getField(3) as int;
  set sequence(int v) => setField(3, v);
  bool hasSequence() => hasField(3);
  void clearSequence() => clearField(3);
  /// 对象类型
  ChatType get chatType => getField(4) as ChatType;
  set chatType(ChatType v) => setField(4, v);
  bool hasChatType() => hasField(4);
  void clearChatType() => clearField(4);
  /// 对象 ID
  String get chatId => getField(5) as String;
  set chatId(String v) => setField(5, v);
  bool hasChatId() => hasField(5);
  void clearChatId() => clearField(5);
  int get beforeSize => getField(6) as int;
  set beforeSize(int v) => setField(6, v);
  bool hasBeforeSize() => hasField(6);
  void clearBeforeSize() => clearField(6);
  /// 获取的消息数
  int get afterSize => getField(7) as int;
  set afterSize(int v) => setField(7, v);
  bool hasAfterSize() => hasField(7);
  void clearAfterSize() => clearField(7);
  String get msgId => getField(8) as String;
  set msgId(String v) => setField(8, v);
  bool hasMsgId() => hasField(8);
  void clearMsgId() => clearField(8);
}

class FileDownloadRecord extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('FileDownloadRecord', createEmptyInstance: create)
    ..aOS(1, 'deviceId', protoName: 'device_id')
    ..aOS(2, 'downloadPath', protoName: 'download_path')
    ..aInt64(3, 'createTime', protoName: 'create_time')
    ..hasRequiredFields = false;

  FileDownloadRecord._() : super();
  factory FileDownloadRecord() => FileDownloadRecord._();
  factory FileDownloadRecord.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory FileDownloadRecord.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  FileDownloadRecord clone() => FileDownloadRecord()..mergeFromMessage(this);
  @override
  FileDownloadRecord copyWith(void Function(FileDownloadRecord) updates) => super.copyWith((message) => updates(message as FileDownloadRecord)) as FileDownloadRecord;
  @override
  BuilderInfo get info_ => _i;
  @override
  FileDownloadRecord createEmptyInstance() => create();
  static FileDownloadRecord create() => FileDownloadRecord._();
  static PbList<FileDownloadRecord> createRepeated() => PbList<FileDownloadRecord>();
  static FileDownloadRecord? _defaultInstance;
  static FileDownloadRecord getDefault() => _defaultInstance ??= create()..freeze();

  String get deviceId => getField(1) as String;
  set deviceId(String v) => setField(1, v);
  bool hasDeviceId() => hasField(1);
  void clearDeviceId() => clearField(1);
  String get downloadPath => getField(2) as String;
  set downloadPath(String v) => setField(2, v);
  bool hasDownloadPath() => hasField(2);
  void clearDownloadPath() => clearField(2);
  Int64 get createTime => getField(3) as Int64;
  set createTime(Int64 v) => setField(3, v);
  bool hasCreateTime() => hasField(3);
  void clearCreateTime() => clearField(3);
}

class MsgListResponseMsgItem extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('MsgListResponseMsgItem', createEmptyInstance: create)
    ..aOS(1, 'msgId', protoName: 'msg_id')
    ..aOM<Sender>(2, 'sender', subBuilder: Sender.create, protoName: 'sender')
    ..aOS(3, 'position', protoName: 'position')
    ..a<ContentType>(4, 'contentType', PbFieldType.OE, defaultOrMaker: ContentType.CONTENT_TYPE_UNKNOWN, valueOf: ContentType.valueOf, enumValues: ContentType.values, protoName: 'content_type')
    ..aOM<Content>(5, 'content', subBuilder: Content.create, protoName: 'content')
    ..aInt64(6, 'sendTime', protoName: 'send_time')
    ..aOM<Instruction1>(7, 'instruction', subBuilder: Instruction1.create, protoName: 'instruction')
    ..aInt64(8, 'isRecall', protoName: 'is_recall')
    ..aOS(9, 'parentId', protoName: 'parent_id')
    ..aInt64(10, 'sequence', protoName: 'sequence')
    ..aInt64(11, 'updateTime', protoName: 'update_time')
    ..aInt64(12, 'editTime', protoName: 'edit_time')
    ..aOM<FileDownloadRecord>(13, 'fileDownloadRecord', subBuilder: FileDownloadRecord.create, protoName: 'file_download_record')
    ..hasRequiredFields = false;

  MsgListResponseMsgItem._() : super();
  factory MsgListResponseMsgItem() => MsgListResponseMsgItem._();
  factory MsgListResponseMsgItem.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory MsgListResponseMsgItem.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  MsgListResponseMsgItem clone() => MsgListResponseMsgItem()..mergeFromMessage(this);
  @override
  MsgListResponseMsgItem copyWith(void Function(MsgListResponseMsgItem) updates) => super.copyWith((message) => updates(message as MsgListResponseMsgItem)) as MsgListResponseMsgItem;
  @override
  BuilderInfo get info_ => _i;
  @override
  MsgListResponseMsgItem createEmptyInstance() => create();
  static MsgListResponseMsgItem create() => MsgListResponseMsgItem._();
  static PbList<MsgListResponseMsgItem> createRepeated() => PbList<MsgListResponseMsgItem>();
  static MsgListResponseMsgItem? _defaultInstance;
  static MsgListResponseMsgItem getDefault() => _defaultInstance ??= create()..freeze();

  /// 消息 ID
  String get msgId => getField(1) as String;
  set msgId(String v) => setField(1, v);
  bool hasMsgId() => hasField(1);
  void clearMsgId() => clearField(1);
  Sender get sender => getField(2) as Sender;
  set sender(Sender v) => setField(2, v);
  bool hasSender() => hasField(2);
  void clearSender() => clearField(2);
  /// 消息位置: 左边 left/右边 right
  String get position => getField(3) as String;
  set position(String v) => setField(3, v);
  bool hasPosition() => hasField(3);
  void clearPosition() => clearField(3);
  ContentType get contentType => getField(4) as ContentType;
  set contentType(ContentType v) => setField(4, v);
  bool hasContentType() => hasField(4);
  void clearContentType() => clearField(4);
  Content get content => getField(5) as Content;
  set content(Content v) => setField(5, v);
  bool hasContent() => hasField(5);
  void clearContent() => clearField(5);
  /// 时间戳(毫秒)
  Int64 get sendTime => getField(6) as Int64;
  set sendTime(Int64 v) => setField(6, v);
  bool hasSendTime() => hasField(6);
  void clearSendTime() => clearField(6);
  /// 指令
  Instruction1 get instruction => getField(7) as Instruction1;
  set instruction(Instruction1 v) => setField(7, v);
  bool hasInstruction() => hasField(7);
  void clearInstruction() => clearField(7);
  /// 消息撤回时间
  Int64 get isRecall => getField(8) as Int64;
  set isRecall(Int64 v) => setField(8, v);
  bool hasIsRecall() => hasField(8);
  void clearIsRecall() => clearField(8);
  /// 引用消息 ID
  String get parentId => getField(9) as String;
  set parentId(String v) => setField(9, v);
  bool hasParentId() => hasField(9);
  void clearParentId() => clearField(9);
  Int64 get sequence => getField(10) as Int64;
  set sequence(Int64 v) => setField(10, v);
  bool hasSequence() => hasField(10);
  void clearSequence() => clearField(10);
  Int64 get updateTime => getField(11) as Int64;
  set updateTime(Int64 v) => setField(11, v);
  bool hasUpdateTime() => hasField(11);
  void clearUpdateTime() => clearField(11);
  /// 最后编辑时间
  Int64 get editTime => getField(12) as Int64;
  set editTime(Int64 v) => setField(12, v);
  bool hasEditTime() => hasField(12);
  void clearEditTime() => clearField(12);
  FileDownloadRecord get fileDownloadRecord => getField(13) as FileDownloadRecord;
  set fileDownloadRecord(FileDownloadRecord v) => setField(13, v);
  bool hasFileDownloadRecord() => hasField(13);
  void clearFileDownloadRecord() => clearField(13);
}

class MsgListBySeqResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('MsgListBySeqResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..pc<MsgListResponseMsgItem>(2, 'msgs', PbFieldType.PM, subBuilder: MsgListResponseMsgItem.create, protoName: 'msgs')
    ..a<int>(3, 'total', PbFieldType.O3, protoName: 'total')
    ..hasRequiredFields = false;

  MsgListBySeqResponse._() : super();
  factory MsgListBySeqResponse() => MsgListBySeqResponse._();
  factory MsgListBySeqResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory MsgListBySeqResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  MsgListBySeqResponse clone() => MsgListBySeqResponse()..mergeFromMessage(this);
  @override
  MsgListBySeqResponse copyWith(void Function(MsgListBySeqResponse) updates) => super.copyWith((message) => updates(message as MsgListBySeqResponse)) as MsgListBySeqResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  MsgListBySeqResponse createEmptyInstance() => create();
  static MsgListBySeqResponse create() => MsgListBySeqResponse._();
  static PbList<MsgListBySeqResponse> createRepeated() => PbList<MsgListBySeqResponse>();
  static MsgListBySeqResponse? _defaultInstance;
  static MsgListBySeqResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 消息数据
  List<MsgListResponseMsgItem> get msgs => getField(2) as List<MsgListResponseMsgItem>;
  /// 消息数
  int get total => getField(3) as int;
  set total(int v) => setField(3, v);
  bool hasTotal() => hasField(3);
  void clearTotal() => clearField(3);
}

/// 通过列出消息
class MsgListRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('MsgListRequest', createEmptyInstance: create)
    ..aOM<RequestHeader>(1, 'header', subBuilder: RequestHeader.create, protoName: 'header')
    ..a<int>(2, 'size', PbFieldType.O3, protoName: 'size')
    ..aOS(3, 'previousMsgId', protoName: 'previous_msg_id')
    ..a<ChatType>(4, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOS(5, 'chatId', protoName: 'chat_id')
    ..hasRequiredFields = false;

  MsgListRequest._() : super();
  factory MsgListRequest() => MsgListRequest._();
  factory MsgListRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory MsgListRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  MsgListRequest clone() => MsgListRequest()..mergeFromMessage(this);
  @override
  MsgListRequest copyWith(void Function(MsgListRequest) updates) => super.copyWith((message) => updates(message as MsgListRequest)) as MsgListRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  MsgListRequest createEmptyInstance() => create();
  static MsgListRequest create() => MsgListRequest._();
  static PbList<MsgListRequest> createRepeated() => PbList<MsgListRequest>();
  static MsgListRequest? _defaultInstance;
  static MsgListRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestHeader get header => getField(1) as RequestHeader;
  set header(RequestHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 获取消息数
  int get size => getField(2) as int;
  set size(int v) => setField(2, v);
  bool hasSize() => hasField(2);
  void clearSize() => clearField(2);
  /// 从指定消息 ID 开始
  String get previousMsgId => getField(3) as String;
  set previousMsgId(String v) => setField(3, v);
  bool hasPreviousMsgId() => hasField(3);
  void clearPreviousMsgId() => clearField(3);
  /// 对象类型
  ChatType get chatType => getField(4) as ChatType;
  set chatType(ChatType v) => setField(4, v);
  bool hasChatType() => hasField(4);
  void clearChatType() => clearField(4);
  /// 对象 ID
  String get chatId => getField(5) as String;
  set chatId(String v) => setField(5, v);
  bool hasChatId() => hasField(5);
  void clearChatId() => clearField(5);
}

class MsgListResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('MsgListResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..pc<MsgListResponseMsgItem>(2, 'msgs', PbFieldType.PM, subBuilder: MsgListResponseMsgItem.create, protoName: 'msgs')
    ..hasRequiredFields = false;

  MsgListResponse._() : super();
  factory MsgListResponse() => MsgListResponse._();
  factory MsgListResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory MsgListResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  MsgListResponse clone() => MsgListResponse()..mergeFromMessage(this);
  @override
  MsgListResponse copyWith(void Function(MsgListResponse) updates) => super.copyWith((message) => updates(message as MsgListResponse)) as MsgListResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  MsgListResponse createEmptyInstance() => create();
  static MsgListResponse create() => MsgListResponse._();
  static PbList<MsgListResponse> createRepeated() => PbList<MsgListResponse>();
  static MsgListResponse? _defaultInstance;
  static MsgListResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 消息数据
  List<MsgListResponseMsgItem> get msgs => getField(2) as List<MsgListResponseMsgItem>;
}

/// 按钮事件回调消息（msg_id 和 value 瘙写 bot 方也能收到）
class ButtonReportRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('ButtonReportRequest', createEmptyInstance: create)
    ..aOM<RequestHeader>(1, 'header', subBuilder: RequestHeader.create, protoName: 'header')
    ..aOS(2, 'msgId', protoName: 'msg_id')
    ..a<ChatType>(3, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOS(4, 'chatId', protoName: 'chat_id')
    ..aOS(5, 'senderId', protoName: 'sender_id')
    ..aOS(6, 'value', protoName: 'value')
    ..hasRequiredFields = false;

  ButtonReportRequest._() : super();
  factory ButtonReportRequest() => ButtonReportRequest._();
  factory ButtonReportRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory ButtonReportRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  ButtonReportRequest clone() => ButtonReportRequest()..mergeFromMessage(this);
  @override
  ButtonReportRequest copyWith(void Function(ButtonReportRequest) updates) => super.copyWith((message) => updates(message as ButtonReportRequest)) as ButtonReportRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  ButtonReportRequest createEmptyInstance() => create();
  static ButtonReportRequest create() => ButtonReportRequest._();
  static PbList<ButtonReportRequest> createRepeated() => PbList<ButtonReportRequest>();
  static ButtonReportRequest? _defaultInstance;
  static ButtonReportRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestHeader get header => getField(1) as RequestHeader;
  set header(RequestHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 消息 ID
  String get msgId => getField(2) as String;
  set msgId(String v) => setField(2, v);
  bool hasMsgId() => hasField(2);
  void clearMsgId() => clearField(2);
  /// 对象类型
  ChatType get chatType => getField(3) as ChatType;
  set chatType(ChatType v) => setField(3, v);
  bool hasChatType() => hasField(3);
  void clearChatType() => clearField(3);
  /// 对象 ID
  String get chatId => getField(4) as String;
  set chatId(String v) => setField(4, v);
  bool hasChatId() => hasField(4);
  void clearChatId() => clearField(4);
  /// 按钮事件发送者 ID
  String get senderId => getField(5) as String;
  set senderId(String v) => setField(5, v);
  bool hasSenderId() => hasField(5);
  void clearSenderId() => clearField(5);
  /// 欲点击按钮的 value
  String get value => getField(6) as String;
  set value(String v) => setField(6, v);
  bool hasValue() => hasField(6);
  void clearValue() => clearField(6);
}

/// 撤回消息
class RecallMsg extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('RecallMsg', createEmptyInstance: create)
    ..p<String>(2, 'msgId', PbFieldType.PS, protoName: 'msg_id')
    ..aOS(3, 'chatId', protoName: 'chat_id')
    ..a<ChatType>(4, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..hasRequiredFields = false;

  RecallMsg._() : super();
  factory RecallMsg() => RecallMsg._();
  factory RecallMsg.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory RecallMsg.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  RecallMsg clone() => RecallMsg()..mergeFromMessage(this);
  @override
  RecallMsg copyWith(void Function(RecallMsg) updates) => super.copyWith((message) => updates(message as RecallMsg)) as RecallMsg;
  @override
  BuilderInfo get info_ => _i;
  @override
  RecallMsg createEmptyInstance() => create();
  static RecallMsg create() => RecallMsg._();
  static PbList<RecallMsg> createRepeated() => PbList<RecallMsg>();
  static RecallMsg? _defaultInstance;
  static RecallMsg getDefault() => _defaultInstance ??= create()..freeze();

  /// 要撤回的信息 ID
  List<String> get msgId => getField(2) as List<String>;
  /// 信息所属对象 ID
  String get chatId => getField(3) as String;
  set chatId(String v) => setField(3, v);
  bool hasChatId() => hasField(3);
  void clearChatId() => clearField(3);
  /// 信息所属对象类型
  ChatType get chatType => getField(4) as ChatType;
  set chatType(ChatType v) => setField(4, v);
  bool hasChatType() => hasField(4);
  void clearChatType() => clearField(4);
}

/// 获取消息列表内的图片
class PicListMsgByMidSeqRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('PicListMsgByMidSeqRequest', createEmptyInstance: create)
    ..a<Int64>(3, 'imageId', PbFieldType.OU6, protoName: 'image_id')
    ..a<ChatType>(4, 'chatType', PbFieldType.OE, defaultOrMaker: ChatType.CT_UNKNOWN, valueOf: ChatType.valueOf, enumValues: ChatType.values, protoName: 'chat_type')
    ..aOS(5, 'chatId', protoName: 'chat_id')
    ..a<Int64>(6, 'earlierQuantities', PbFieldType.OU6, protoName: 'earlier_quantities')
    ..a<Int64>(7, 'latestQuantities', PbFieldType.OU6, protoName: 'latest_quantities')
    ..hasRequiredFields = false;

  PicListMsgByMidSeqRequest._() : super();
  factory PicListMsgByMidSeqRequest() => PicListMsgByMidSeqRequest._();
  factory PicListMsgByMidSeqRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory PicListMsgByMidSeqRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  PicListMsgByMidSeqRequest clone() => PicListMsgByMidSeqRequest()..mergeFromMessage(this);
  @override
  PicListMsgByMidSeqRequest copyWith(void Function(PicListMsgByMidSeqRequest) updates) => super.copyWith((message) => updates(message as PicListMsgByMidSeqRequest)) as PicListMsgByMidSeqRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  PicListMsgByMidSeqRequest createEmptyInstance() => create();
  static PicListMsgByMidSeqRequest create() => PicListMsgByMidSeqRequest._();
  static PbList<PicListMsgByMidSeqRequest> createRepeated() => PbList<PicListMsgByMidSeqRequest>();
  static PicListMsgByMidSeqRequest? _defaultInstance;
  static PicListMsgByMidSeqRequest getDefault() => _defaultInstance ??= create()..freeze();

  /// 图片 ID
  Int64 get imageId => getField(3) as Int64;
  set imageId(Int64 v) => setField(3, v);
  bool hasImageId() => hasField(3);
  void clearImageId() => clearField(3);
  /// 会话类型
  ChatType get chatType => getField(4) as ChatType;
  set chatType(ChatType v) => setField(4, v);
  bool hasChatType() => hasField(4);
  void clearChatType() => clearField(4);
  /// 会话 ID
  String get chatId => getField(5) as String;
  set chatId(String v) => setField(5, v);
  bool hasChatId() => hasField(5);
  void clearChatId() => clearField(5);
  /// 前面（消息时间较早）的图片数量
  Int64 get earlierQuantities => getField(6) as Int64;
  set earlierQuantities(Int64 v) => setField(6, v);
  bool hasEarlierQuantities() => hasField(6);
  void clearEarlierQuantities() => clearField(6);
  /// 后面（消息时间较新）的图片数量
  Int64 get latestQuantities => getField(7) as Int64;
  set latestQuantities(Int64 v) => setField(7, v);
  bool hasLatestQuantities() => hasField(7);
  void clearLatestQuantities() => clearField(7);
}
