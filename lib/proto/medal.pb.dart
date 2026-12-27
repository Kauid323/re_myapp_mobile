// lib/proto/medal.pb.dart -- NEW in v1.0.12+13, from out/asm/myapp_mobile/proto/medal.pb.dart disassembly (not in full.proto)
// Hand-written to be semantically equivalent to full.proto, using package:protobuf's
// GeneratedMessage API directly (protoc is not available in this environment).
// Field-level /// comments are carried over verbatim from the matching `//` comment
// in full.proto so the original field semantics stay documented.

import 'package:protobuf/protobuf.dart';

import 'common/common.pb.dart';

/// 获取勋章列表请求。新增于 v1.0.12+13， full.proto 正文无此消息，按新版反汇编 proto/medal.pb.dart 重建。
class MedalListRequest extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('MedalListRequest', createEmptyInstance: create)
    ..aOM<RequestHeader>(1, 'header', subBuilder: RequestHeader.create, protoName: 'header')
    ..hasRequiredFields = false;

  MedalListRequest._() : super();
  factory MedalListRequest() => MedalListRequest._();
  factory MedalListRequest.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory MedalListRequest.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  MedalListRequest clone() => MedalListRequest()..mergeFromMessage(this);
  @override
  MedalListRequest copyWith(void Function(MedalListRequest) updates) => super.copyWith((message) => updates(message as MedalListRequest)) as MedalListRequest;
  @override
  BuilderInfo get info_ => _i;
  @override
  MedalListRequest createEmptyInstance() => create();
  static MedalListRequest create() => MedalListRequest._();
  static PbList<MedalListRequest> createRepeated() => PbList<MedalListRequest>();
  static MedalListRequest? _defaultInstance;
  static MedalListRequest getDefault() => _defaultInstance ??= create()..freeze();

  RequestHeader get header => getField(1) as RequestHeader;
  set header(RequestHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
}

/// 获取勋章列表响应。新增于 v1.0.12+13，意义上与 full.proto 的 GetSelfMedal 类似但是独立的新接口。
class MedalListResponse extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('MedalListResponse', createEmptyInstance: create)
    ..aOM<ResponseHeader>(1, 'header', subBuilder: ResponseHeader.create, protoName: 'header')
    ..pc<Medal>(2, 'medals', PbFieldType.PM, subBuilder: Medal.create, protoName: 'medals')
    ..hasRequiredFields = false;

  MedalListResponse._() : super();
  factory MedalListResponse() => MedalListResponse._();
  factory MedalListResponse.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory MedalListResponse.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  MedalListResponse clone() => MedalListResponse()..mergeFromMessage(this);
  @override
  MedalListResponse copyWith(void Function(MedalListResponse) updates) => super.copyWith((message) => updates(message as MedalListResponse)) as MedalListResponse;
  @override
  BuilderInfo get info_ => _i;
  @override
  MedalListResponse createEmptyInstance() => create();
  static MedalListResponse create() => MedalListResponse._();
  static PbList<MedalListResponse> createRepeated() => PbList<MedalListResponse>();
  static MedalListResponse? _defaultInstance;
  static MedalListResponse getDefault() => _defaultInstance ??= create()..freeze();

  ResponseHeader get header => getField(1) as ResponseHeader;
  set header(ResponseHeader v) => setField(1, v);
  bool hasHeader() => hasField(1);
  void clearHeader() => clearField(1);
  /// 勋章列表。tag=2 为按全文一贯的 header=1/数据=2 约定推断（参考 GetSelfMedal/ClientsResponse 等），反汇编中该 pc() 调用没有显式 tag 立即数，没有直接指令证据，按约定填写。
  List<Medal> get medals => getField(2) as List<Medal>;
}
