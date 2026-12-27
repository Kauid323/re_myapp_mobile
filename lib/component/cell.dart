import 'package:flutter/material.dart';

/// 通用列表项组件：左侧头像/图标 + 中间标题（可选副标题）+ 右侧箭头/自定义尾部内容。
///
/// 对应反汇编 `component/cell.dart` 中的 `Cell`（`StatefulWidget`，class id 2364）/
/// `_CellState`（class id 1864）。反汇编 `_CellState.build()` 里能直接读到的真实证据：
/// - 标题用 `Text`，`TextStyle(color: Colors.black, fontSize: 13, fontWeight: <某个
///   FontWeight 常量>)`（反汇编只能看到引用了一个 `Obj!FontWeight` 对象，看不出具体
///   是 normal 还是 bold 等字面量，这里按列表标题的常见习惯先定为 [FontWeight.w500]）。
/// - 右侧箭头用 `Image.asset('images/dashboard/dashboard_right_arrow.png')`，外面包了
///   一层 `Container(width: 7, height: 12, margin: <EdgeInsets>)`。
/// - 外层整体是一个 `Row`，再套一层 `Container`（反汇编里有 `width`/`height`/`margin`
///   的具名参数引用，但 `height` 取自 `MediaQuery.of(context).textScaleFactor` 相关的
///   一个 double，具体用途无法从文本确认，这里不照抄这个不确定的动态高度，改成普通的
///   纵向 padding），最外层用 `InkWell` 包裹并设置点击回调（反汇编里能看到闭包里调用了
///   `widget` 的某个函数字段，但字段名没有留下文本，按 CONTRACT 约定命名为 `onTap`）。
///
/// TODO(rebuild): 反汇编中没有看到"左侧头像/图标"的直接证据（`build()` 里实际取用的
/// 只有标题文本和右侧箭头相关内容）。"左头像/图标 + 中间标题副标题 + 右侧箭头/开关"是
/// 委托任务描述里给出的通用列表项语义（对应联系人列表、设置页等场景的通用需求），这里
/// 按这个语义加上了可选的 [leading] / [subtitle] / [trailing]，不要把它们误当成反汇编
/// 直接还原出来的字段 —— 如果某个具体页面只需要"纯文字 + 箭头"，不传 [leading] 即可。
class Cell extends StatefulWidget {
  const Cell({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.showArrow = true,
    this.titleStyle,
    this.subtitleStyle,
    this.backgroundColor,
    this.padding,
  });

  /// 主标题文本。反汇编里确认存在、样式为 13号黑色字。
  final String title;

  /// 副标题（可选），显示在标题下方，用于联系人签名、设置项说明，以及
  /// 会话列表"[@你] ..."这类需要局部高亮的富文本摘要——类型放宽成 [Widget]
  /// 而不是 [String]，调用方自己决定用 [Text] 还是 [RichText]。
  final Widget? subtitle;

  /// 左侧内容：常见用法是配合 `ChatWidgets.buildAvatarWidget` 显示头像，或者传一个
  /// `Icon`；为空时不占位，整体退化成"纯文字 + 箭头"。
  final Widget? leading;

  /// 右侧自定义内容，例如 `Switch`、提示文本、徽标等；不为空时优先于
  /// [showArrow] 的默认箭头显示。
  final Widget? trailing;

  /// 点击整行的回调。
  final VoidCallback? onTap;

  /// 长按整行的回调（可选）。
  final VoidCallback? onLongPress;

  /// 没有传 [trailing] 时，是否显示反汇编里确认存在的默认右箭头图标
  /// （`images/dashboard/dashboard_right_arrow.png`）。
  final bool showArrow;

  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;

  @override
  State<Cell> createState() => _CellState();
}

class _CellState extends State<Cell> {
  @override
  Widget build(BuildContext context) {
    final TextStyle resolvedTitleStyle = widget.titleStyle ??
        const TextStyle(
          color: Colors.black,
          fontSize: 13,
          // TODO(rebuild): 见类注释，具体 FontWeight 未能从反汇编确认，先用 w500。
          fontWeight: FontWeight.w500,
        );
    final TextStyle resolvedSubtitleStyle = widget.subtitleStyle ??
        const TextStyle(
          color: Colors.grey,
          fontSize: 12,
        );

    final Widget trailingWidget = widget.trailing ??
        (widget.showArrow
            ? Container(
                width: 7,
                height: 12,
                margin: const EdgeInsets.only(left: 8),
                child: Image.asset(
                  'images/dashboard/dashboard_right_arrow.png',
                  fit: BoxFit.contain,
                  // 反汇编只留下了资源路径字符串，原始图片二进制按约定不从 APK 里拷贝，
                  // 这里加一个容错，避免本地没放资源文件时整页崩掉。
                  errorBuilder: (BuildContext context, Object error,
                          StackTrace? stackTrace) =>
                      const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                ),
              )
            : const SizedBox.shrink());

    final List<Widget> titleColumn = <Widget>[
      Text(
        widget.title,
        style: resolvedTitleStyle,
        overflow: TextOverflow.ellipsis,
      ),
    ];
    if (widget.subtitle != null) {
      titleColumn
        ..add(const SizedBox(height: 2))
        ..add(
          DefaultTextStyle.merge(
            style: resolvedSubtitleStyle,
            child: widget.subtitle!,
          ),
        );
    }

    final Widget row = Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      verticalDirection: VerticalDirection.down,
      // Flutter 3.0.x 的 Row/Flex 没有 clipBehavior 具名参数（这是后来才加入的），
      // 默认行为本来就是不裁剪，和这里想要的 Clip.none 等价，直接去掉。
      children: <Widget>[
        if (widget.leading != null) ...<Widget>[
          widget.leading!,
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: titleColumn,
          ),
        ),
        trailingWidget,
      ],
    );

    return InkWell(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      // 反汇编里能看到 InkWell 的 highlightShape / containedInkWell / enableFeedback
      // 等几个布尔/枚举字段被显式设置，具体取值无法从文本确认。
      // InkWell 构造函数不暴露 highlightShape（内部固定 BoxShape.rectangle）和
      // containedInkWell（InkWell 内部固定传 true 给 InkResponse，只有 InkResponse
      // 自己的构造函数才暴露这个参数）——这两个本来想设的值和默认行为一致，去掉。
      child: Container(
        color: widget.backgroundColor,
        padding: widget.padding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: row,
      ),
    );
  }
}
