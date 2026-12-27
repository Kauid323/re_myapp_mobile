// lib/proto/google/protobuf/any.pb.dart -- yh.full.proto import "google/protobuf/any.proto"
// Hand-written to be semantically equivalent to full.proto, using package:protobuf's
// GeneratedMessage API directly (protoc is not available in this environment).
// Field-level /// comments are carried over verbatim from the matching `//` comment
// in full.proto so the original field semantics stay documented.

import 'package:protobuf/protobuf.dart';

/// 标准 protobuf Any 消息（google.protobuf.Any）。
class Any extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('Any', createEmptyInstance: create)
    ..aOS(1, 'typeUrl', protoName: 'type_url')
    ..a<List<int>>(2, 'value', PbFieldType.OY, protoName: 'value')
    ..hasRequiredFields = false;

  Any._() : super();
  factory Any() => Any._();
  factory Any.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory Any.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  Any clone() => Any()..mergeFromMessage(this);
  @override
  Any copyWith(void Function(Any) updates) => super.copyWith((message) => updates(message as Any)) as Any;
  @override
  BuilderInfo get info_ => _i;
  @override
  Any createEmptyInstance() => create();
  static Any create() => Any._();
  static PbList<Any> createRepeated() => PbList<Any>();
  static Any? _defaultInstance;
  static Any getDefault() => _defaultInstance ??= create()..freeze();

  String get typeUrl => getField(1) as String;
  set typeUrl(String v) => setField(1, v);
  bool hasTypeUrl() => hasField(1);
  void clearTypeUrl() => clearField(1);
  List<int> get value => getField(2) as List<int>;
  set value(List<int> v) => setField(2, v);
  bool hasValue() => hasField(2);
  void clearValue() => clearField(2);
}
