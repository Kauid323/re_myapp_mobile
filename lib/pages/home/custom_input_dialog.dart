// lib/pages/home/custom_input_dialog.dart
//
// 重建自反汇编 asm/myapp_mobile/pages/home/custom_input_dialog.dart（7177 行，已完整
// 读完）。反汇编证据：
// - `class CustomInputDialog extends StatefulWidget`（文件末尾，只看到 `createState()`，
//   字段本身是 StatefulWidget 的隐式字段，反汇编文本里没有展开字段 getter）。
// - `class _CustomInputDialogState extends State<CustomInputDialog>`，内部两次出现
//   `TextEditingController()` 分配 + 初始化（对应两个不同的输入框场景，行号约
//   3367/3877，各自独立的 build 分支），并出现两次 `TextField()` 分配（约
//   3605-3606、4115-4116）、三次 `Navigator.pop()`（约 6829/6918/7050，分别对应
//   “确定”“取消”“点击遮罩关闭”三种退出路径）。
// - 在 `InputMessageView.dart` 里唯一的真实调用点（`buildInstructionView` 内，
//   地址 0x797450 附近）显示：`CustomInputDialog()` 构造时传入了 4 个字段——
//   一段字符串（来自 `Instruction.customJson()`，也就是机器人自定义表单的 JSON 配置）、
//   两个闭包（确认/取消回调）、一个整数（`$_getSZ()`，推断是某个列表长度）。这说明
//   *原始* 用法其实是一个"按机器人指令的 JSON 配置渲染表单输入"的专用弹窗，不是单纯
//   的重命名弹窗。
//
// 和委托任务描述的出入说明（必须在任务汇报里重复一次，这里先在代码注释里记录）：
// 任务描述把 CustomInputDialog 定位成"通用输入弹窗，比如重命名群/备注名"，并给了
// `static Future<String?> show(...)` 的签名建议；但反汇编里唯一能找到的真实调用点
// 其实是机器人自定义表单（`Instruction.customJson()` 驱动），构造参数是
// "JSON 配置 + 两个回调 + 一个计数"，和"标题/初始值/hintText 的简单文本输入"语义不同。
// 两者都有价值：
// - 为了让 InputMessageView 等其它模块能直接拿到"改群名/改备注"这种通用能力（任务
//   描述明确要求的 `static Future<String?> show(...)`），本文件保留并实现了这个
//   静态方法，内部走一个简单的单行文本输入对话框。
// - 同时，`CustomInputDialog` 的 widget 本体改成一个更通用的"带标题 + 文本框 + 确认/
//   取消按钮"的 StatefulWidget，构造参数覆盖反汇编证据里出现的要素（初始文本、
//   confirm/cancel 回调），但不强行照抄反汇编里"JSON 表单"这个更复杂、且反汇编没有
//   展开具体渲染逻辑的分支——那部分（按机器人指令 JSON 动态渲染表单字段）反汇编里
//   确实是空壳信息（没有看到具体渲染每个表单字段的代码被摊开），按 CONTRACT 0.4 节
//   标注为 TODO，不在本文件强行还原。
// TODO(rebuild): 反汇编证据显示原始 CustomInputDialog 构造参数包含一个 JSON 字符串
// 和一个整数计数（用于渲染机器人自定义表单字段列表），这部分没有找到具体渲染逻辑的
// 完整反汇编摊开，未在本文件还原；如果后续需要支持机器人自定义表单输入，需要单独
// 扩展 CustomInputDialog 或新增一个专门的表单弹窗 widget。

import 'package:flutter/material.dart';

/// 通用文本输入弹窗。
///
/// 对应反汇编 `custom_input_dialog.dart` 里 `_CustomInputDialogState` 的核心结构
/// （`TextEditingController` + `TextField` + 确认/取消两个 `Navigator.pop()` 出口），
/// 按任务约定的签名重建成一个通用弹窗（重命名群/改备注名等场景）。
class CustomInputDialog extends StatefulWidget {
  const CustomInputDialog({
    Key? key,
    this.title,
    this.initialValue,
    this.hintText,
    this.maxLength,
    this.maxLines = 1,
    this.onConfirm,
    this.onCancel,
  }) : super(key: key);

  /// 弹窗标题，例如"修改群名称"。
  final String? title;

  /// 输入框初始文字。
  final String? initialValue;

  /// 输入框 hint。
  final String? hintText;

  /// 最大输入长度；为空表示不限制。
  final int? maxLength;

  /// 输入框最大行数，默认单行。
  final int maxLines;

  /// 点击"确定"时的回调，参数是输入框最终文字；不设置时仅通过 [show] 的返回值拿结果。
  ///
  /// TODO(rebuild): 对应反汇编里传进 `CustomInputDialog` 构造函数的两个闭包字段之一
  /// （field_f），原始语义是机器人表单的"确认"回调，这里简化为"拿到最终输入文字"。
  final ValueChanged<String>? onConfirm;

  /// 点击"取消"/关闭弹窗时的回调。
  ///
  /// 对应反汇编构造函数里的另一个闭包字段（field_13）。
  final VoidCallback? onCancel;

  @override
  State<CustomInputDialog> createState() => _CustomInputDialogState();

  /// 弹出一个单行（或多行）文本输入对话框，返回用户确认的文字；用户取消则返回 null。
  ///
  /// 这是任务描述里要求的通用入口，例如：
  /// ```dart
  /// final newName = await CustomInputDialog.show(
  ///   context,
  ///   title: '修改群名称',
  ///   initialValue: group.groupName,
  ///   hintText: '请输入群名称',
  /// );
  /// ```
  static Future<String?> show(
    BuildContext context, {
    String? title,
    String? initialValue,
    String? hintText,
    int? maxLength,
    int maxLines = 1,
  }) {
    return showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return CustomInputDialog(
          title: title,
          initialValue: initialValue,
          hintText: hintText,
          maxLength: maxLength,
          maxLines: maxLines,
        );
      },
    );
  }
}

class _CustomInputDialogState extends State<CustomInputDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleConfirm() {
    final String value = _controller.text;
    widget.onConfirm?.call(value);
    Navigator.of(context).pop(value);
  }

  void _handleCancel() {
    widget.onCancel?.call();
    Navigator.of(context).pop(null);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: widget.title == null ? null : Text(widget.title!),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: widget.maxLength,
        maxLines: widget.maxLines,
        decoration: InputDecoration(
          hintText: widget.hintText,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _handleCancel,
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: _handleConfirm,
          child: const Text('确定'),
        ),
      ],
    );
  }
}
