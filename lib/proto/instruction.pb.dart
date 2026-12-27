// lib/proto/instruction.pb.dart -- Instruction / Menu (指令) messages from full.proto
// Hand-written to be semantically equivalent to full.proto, using package:protobuf's
// GeneratedMessage API directly (protoc is not available in this environment).
// Field-level /// comments are carried over verbatim from the matching `//` comment
// in full.proto so the original field semantics stay documented.

import 'package:protobuf/protobuf.dart';
import 'package:fixnum/fixnum.dart';

class Instruction extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('Instruction', createEmptyInstance: create)
    ..aInt64(1, 'id', protoName: 'id')
    ..aOS(2, 'botId', protoName: 'bot_id')
    ..aOS(3, 'name', protoName: 'name')
    ..aOS(4, 'desc', protoName: 'desc')
    ..a<int>(5, 'instructionType', PbFieldType.O3, protoName: 'instruction_type')
    ..aOS(6, 'hintText', protoName: 'hint_text')
    ..aOS(7, 'defaultText', protoName: 'default_text')
    ..aInt64(8, 'createTime', protoName: 'create_time')
    ..aInt64(9, 'sort', protoName: 'sort')
    ..aOS(10, 'customJson', protoName: 'custom_json')
    ..aOS(11, 'botName', protoName: 'bot_name')
    ..hasRequiredFields = false;

  Instruction._() : super();
  factory Instruction() => Instruction._();
  factory Instruction.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory Instruction.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  Instruction clone() => Instruction()..mergeFromMessage(this);
  @override
  Instruction copyWith(void Function(Instruction) updates) => super.copyWith((message) => updates(message as Instruction)) as Instruction;
  @override
  BuilderInfo get info_ => _i;
  @override
  Instruction createEmptyInstance() => create();
  static Instruction create() => Instruction._();
  static PbList<Instruction> createRepeated() => PbList<Instruction>();
  static Instruction? _defaultInstance;
  static Instruction getDefault() => _defaultInstance ??= create()..freeze();

  Int64 get id => getField(1) as Int64;
  set id(Int64 v) => setField(1, v);
  bool hasId() => hasField(1);
  void clearId() => clearField(1);
  String get botId => getField(2) as String;
  set botId(String v) => setField(2, v);
  bool hasBotId() => hasField(2);
  void clearBotId() => clearField(2);
  /// 指令名
  String get name => getField(3) as String;
  set name(String v) => setField(3, v);
  bool hasName() => hasField(3);
  void clearName() => clearField(3);
  /// 指令描述
  String get desc => getField(4) as String;
  set desc(String v) => setField(4, v);
  bool hasDesc() => hasField(4);
  void clearDesc() => clearField(4);
  /// 指令类型（1-普通指令, 2-直发指令, 5-自定义输入指令）
  int get instructionType => getField(5) as int;
  set instructionType(int v) => setField(5, v);
  bool hasInstructionType() => hasField(5);
  void clearInstructionType() => clearField(5);
  /// 输入框提示文字
  String get hintText => getField(6) as String;
  set hintText(String v) => setField(6, v);
  bool hasHintText() => hasField(6);
  void clearHintText() => clearField(6);
  /// 输入框默认文字
  String get defaultText => getField(7) as String;
  set defaultText(String v) => setField(7, v);
  bool hasDefaultText() => hasField(7);
  void clearDefaultText() => clearField(7);
  Int64 get createTime => getField(8) as Int64;
  set createTime(Int64 v) => setField(8, v);
  bool hasCreateTime() => hasField(8);
  void clearCreateTime() => clearField(8);
  /// 和排序相关 不确定
  Int64 get sort => getField(9) as Int64;
  set sort(Int64 v) => setField(9, v);
  bool hasSort() => hasField(9);
  void clearSort() => clearField(9);
  /// 表单
  String get customJson => getField(10) as String;
  set customJson(String v) => setField(10, v);
  bool hasCustomJson() => hasField(10);
  void clearCustomJson() => clearField(10);
  /// 机器人名称
  String get botName => getField(11) as String;
  set botName(String v) => setField(11, v);
  bool hasBotName() => hasField(11);
  void clearBotName() => clearField(11);
}

class Menu extends GeneratedMessage {
  static final BuilderInfo _i = BuilderInfo('Menu', createEmptyInstance: create)
    ..aInt64(1, 'id', protoName: 'id')
    ..aOS(2, 'botId', protoName: 'bot_id')
    ..aOS(3, 'menuId', protoName: 'menu_id')
    ..aOS(4, 'name', protoName: 'name')
    ..aOS(5, 'param', protoName: 'param')
    ..a<int>(6, 'menuType', PbFieldType.O3, protoName: 'menu_type')
    ..aInt64(7, 'createTime', protoName: 'create_time')
    ..aInt64(8, 'sort', protoName: 'sort')
    ..aInt64(9, 'hidden', protoName: 'hidden')
    ..a<int>(10, 'menuAction', PbFieldType.O3, protoName: 'menu_action')
    ..aOS(99, 'status', protoName: 'status')
    ..hasRequiredFields = false;

  Menu._() : super();
  factory Menu() => Menu._();
  factory Menu.fromBuffer(List<int> i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromBuffer(i, r);
  factory Menu.fromJson(String i, [ExtensionRegistry r = ExtensionRegistry.EMPTY]) => create()..mergeFromJson(i, r);
  @override
  Menu clone() => Menu()..mergeFromMessage(this);
  @override
  Menu copyWith(void Function(Menu) updates) => super.copyWith((message) => updates(message as Menu)) as Menu;
  @override
  BuilderInfo get info_ => _i;
  @override
  Menu createEmptyInstance() => create();
  static Menu create() => Menu._();
  static PbList<Menu> createRepeated() => PbList<Menu>();
  static Menu? _defaultInstance;
  static Menu getDefault() => _defaultInstance ??= create()..freeze();

  Int64 get id => getField(1) as Int64;
  set id(Int64 v) => setField(1, v);
  bool hasId() => hasField(1);
  void clearId() => clearField(1);
  String get botId => getField(2) as String;
  set botId(String v) => setField(2, v);
  bool hasBotId() => hasField(2);
  void clearBotId() => clearField(2);
  String get menuId => getField(3) as String;
  set menuId(String v) => setField(3, v);
  bool hasMenuId() => hasField(3);
  void clearMenuId() => clearField(3);
  String get name => getField(4) as String;
  set name(String v) => setField(4, v);
  bool hasName() => hasField(4);
  void clearName() => clearField(4);
  /// 内容
  String get param => getField(5) as String;
  set param(String v) => setField(5, v);
  bool hasParam() => hasField(5);
  void clearParam() => clearField(5);
  /// 按钮类型: 1-普通按钮 2-选中按钮 3-下拉选择
  int get menuType => getField(6) as int;
  set menuType(int v) => setField(6, v);
  bool hasMenuType() => hasField(6);
  void clearMenuType() => clearField(6);
  Int64 get createTime => getField(7) as Int64;
  set createTime(Int64 v) => setField(7, v);
  bool hasCreateTime() => hasField(7);
  void clearCreateTime() => clearField(7);
  Int64 get sort => getField(8) as Int64;
  set sort(Int64 v) => setField(8, v);
  bool hasSort() => hasField(8);
  void clearSort() => clearField(8);
  Int64 get hidden => getField(9) as Int64;
  set hidden(Int64 v) => setField(9, v);
  bool hasHidden() => hasField(9);
  void clearHidden() => clearField(9);
  /// 操作类型
  int get menuAction => getField(10) as int;
  set menuAction(int v) => setField(10, v);
  bool hasMenuAction() => hasField(10);
  void clearMenuAction() => clearField(10);
  /// 选择的选项,在选择按钮的时候也作为状态,选中为 1,未选中为 0
  String get status => getField(99) as String;
  set status(String v) => setField(99, v);
  bool hasStatus() => hasField(99);
  void clearStatus() => clearField(99);
}
