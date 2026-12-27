// lib/pages/home/input_text_controller.dart
//
// 重建自反汇编 asm/myapp_mobile/pages/home/input_text_controller.dart
// （class id 1591，`class InputTextController extends TextEditingController`）。
// 反汇编证据总结（完整读完全文 774 行后提炼，细节见各方法注释）：
// - 构造函数：调用 super()，把字段 field_2b（这里叫 [_previousText]）初始化成 ""，
//   然后 `addListener(_onListenText)`。
// - `_onListenText()`：用一个经过虚表派发的比较（反汇编里是 `LoadClassIdInstr` +
//   手动调用表项，推断等价于字符串长度比较）判断“新文本是不是比旧文本短”（即发生了
//   删除操作）；是的话调用 `deleteBlock()`，然后把 field_2b 更新成当前 text。
// - `deleteBlock()`：用零宽空格 "\u200b"（反汇编字符串字面量原样保留）作为不可见
//   定界符，统计删除前后文本里 "\u200b" 的出现次数：次数不变就什么都不做（说明这次
//   删除没有碰到定界符）；次数变化时，会从光标位置往回找配对的定界符，一次性把整段
//   “特殊块”（反汇编里能看到两种子分支：一种会 substring 后 contains("]")
//   再 lastIndexOf("@")，另一种会 lastIndexOf("[.")）连同定界符一起用
//   replaceRange(..., "") 删掉，再 setCursorPosition() 挪到块的起始位置。
//   两个分支合起来的语义是：“光标紧跟在一个用 \u200b...\u200b 包起来的块（@提及，
//   或者形如 [xxx] 的表情/图片占位块）后面时，按一次删除键要把整个块删掉，而不是
//   只删一个字符”。
//   TODO(rebuild): 两个分支具体的字符串边界计算在反汇编里经过多次 substring/
//   lastIndexOf 嵌套，寄存器层面没能 100% 摊平还原到每一个字符偏移；这里用一个
//   语义等价、基于正则表达式的实现替代（统一按 \u200b 包裹的块处理），具体贴着哪种
//   子分支没有保留微观差异，不保证和原始实现逐字节一致。
// - `addEmoji(String emoji)`：反汇编是 insertStringToCursorPosition(emoji + "\u200b")，
//   即表情文字后面紧跟一个零宽空格再插入光标处——和 @提及用的是同一套“用 \u200b 定界
//   一个不可拆分块”的机制。
// - `insertStringToCursorPosition(String str)`：光标（selection）无效（-1,-1）时直接
//   整体替换 text；否则用 replaceRange(selection.start, selection.end, str) 替换选区，
//   替换后把光标移动到 旧 selection.start + str.length 处。两种分支都会调用
//   setCursorPosition()。
// - `setCursorPosition(int offset)`：selection = selection.copyWith(baseOffset: offset)
//   ——反汇编只看到 baseOffset 被显式传参，extentOffset 没有在这次调用里被覆盖，
//   但 Flutter TextSelection.copyWith 不传 extentOffset 时会沿用旧值，等效于把
//   旧的 collapsed 光标整体移动到新 offset（因为调用前 baseOffset == extentOffset）。
//   这里用 TextSelection.collapsed(offset: offset) 达到同样效果，语义更直白。
// - `buildTextSpan()`：反汇编里能看到构造了一个外层 TextSpan(style: <收起的>, children:
//   [内层 TextSpan(text: <整段文本>, style: Instance_TextStyle)])——说明原始实现里
//   “整段文字只用一个 TextStyle”，没有看到按 @提及 分段上色的证据（也就是说高亮可能是
//   通过别的机制实现，比如这个方法反编译没摊开完）。
//   TODO(rebuild): 为了满足 CONTRACT/任务要求的“@提及高亮”，这里在反汇编证据之外，
//   按合理推断加上了对 \u200b@xxx\u200b 块的高亮分段渲染（不是从反汇编直接证实的，
//   是本文件在 0.4 节允许范围内做的最小可用扩展），用注释标出。
//
// === 1.0.12+13 新增（相对 1.0.x 旧版反汇编 +88 行）===
// - 新方法 `replaceNewLine()`：对应新反汇编 `input_text_controller.dart`（862 行，旧版
//   774 行）里新增的同名方法（地址 0x638020）。证据链完整：
//   1. 若当前 text 不包含 "\r"，直接返回（no-op）；
//   2. 否则 `text.replaceAll("\r", "\n")`，`text =` 赋值回去，并用替换前缓存的某个
//      偏移量调用 `setCursorPosition()`（寄存器层面是把替换前 selection 相关字段的某个
//      int 字段原样传回，语义上等价于“尽量保持光标原来的位置不变”，这里用替换前的
//      `selection.baseOffset` 实现同样效果，不保证逐寄存器对应）。
//   3. 调用方（见 `InputMessageView.dart` 新增的 `buildTextField()` 文本框 `onChanged`
//      闭包，地址 0x7e39d0）：**只在 `Platform.isIOS` 为 true 时**才调用
//      `InputTextController.replaceNewLine()`；Android 分支什么都不做。推断这是因为
//      iOS 输入法/外接键盘换行有时会产出 "\r" 而不是 "\n"，这里统一成 "\n"，和
//      Android 行为保持一致。
//
// fengtwemoji 表情包未加入依赖（CONTRACT.md 0.1 节），本文件不直接依赖它；真正展示
// 表情面板的占位 Widget 由 InputMessageView 负责。

import 'package:flutter/material.dart';

/// 用来包裹“不可拆分块”（@提及 / 表情+zwsp）的零宽空格定界符。
/// 反汇编字符串字面量原样保留，不是普通空格。
const String kZeroWidthSpace = '\u200b';

/// 匹配 `\u200b@显示名\u200b` 形式的 @ 提及块。
final RegExp _mentionBlockPattern =
    RegExp('$kZeroWidthSpace@[^$kZeroWidthSpace]*$kZeroWidthSpace');

/// 聊天输入框专用的 [TextEditingController]。
///
/// 负责：
/// - 跟踪文字变化，删除操作命中 @提及/表情块时整块删除（[deleteBlock]）；
/// - 在光标处插入表情文字（[addEmoji]）；
/// - 插入 @提及 块并记录被提及的用户 id，供发送消息时填充 proto `Content.at`
///   字段（[insertMention] / [mentionedUserIds]）；
/// - 给 @提及 块加上高亮样式（[buildTextSpan]，见上方 TODO 说明）。
class InputTextController extends TextEditingController {
  InputTextController() : super() {
    _previousText = text;
    addListener(_onListenText);
  }

  /// 上一次文字变化后记录下来的文本，用来判断这次变化是不是“变短了”（删除）。
  late String _previousText;

  /// 当前文本里，被 @ 到的用户 id -> 显示昵称。发送消息前可以用
  /// [mentionedUserIds] 取出全部 id 填进 proto `Content.at`（repeated string）。
  ///
  /// TODO(rebuild): 反汇编里没有看到一个独立的“记录被提及用户”的结构（@提及具体怎么
  /// 和 `Content.at` 字段对应，在 InputMessageView 的反汇编里也没能找到直接证据），
  /// 这里按“UI 侧维护一份提及列表，发送时取出来”这个最小可用假设实现。
  final Map<String, String> _mentions = <String, String>{};

  /// 当前文本里仍然存在（没有被删除/撤销）的被提及用户 id 列表。
  List<String> get mentionedUserIds {
    _pruneRemovedMentions();
    return _mentions.keys.toList(growable: false);
  }

  void _pruneRemovedMentions() {
    if (_mentions.isEmpty) {
      return;
    }
    final Set<String> remainingNicknames = _mentionBlockPattern
        .allMatches(text)
        .map((Match m) => m.group(0)!)
        .map(
          (String block) => block.substring(2, block.length - 1),
        )
        .toSet();
    _mentions.removeWhere(
      (String id, String nickname) => !remainingNicknames.contains(nickname),
    );
  }

  /// 监听文字变化：发生“变短”（删除）时尝试整块删除 @提及/表情块。
  ///
  /// 对应反汇编 `_onListenText`：比较新旧文本长度，变短才调用 [deleteBlock]。
  void _onListenText() {
    final bool becameShorter = text.length < _previousText.length;
    if (becameShorter) {
      deleteBlock();
    }
    _previousText = text;
  }

  /// 光标紧跟在一个 `\u200b...\u200b` 块之后时，一次性删除整个块。
  ///
  /// 见文件头部关于 [deleteBlock] 的反汇编证据说明。
  void deleteBlock() {
    final TextSelection sel = selection;
    if (!sel.isValid || !sel.isCollapsed) {
      // 反汇编里对应 field_7/field_f（baseOffset/extentOffset）任一为 -1，
      // 或者两者不相等（非折叠选区）时直接返回，不做整块删除。
      return;
    }
    final int cursor = sel.baseOffset;
    if (cursor <= 0) {
      return;
    }
    // 删除前后 \u200b 总数相同，说明这次删除没有删到定界符本身，不需要整块处理
    // （对应反汇编里两次 allMatches(length) 相等时跳过的分支）。
    final int beforeCount = kZeroWidthSpace.allMatches(_previousText).length;
    final int afterCount = kZeroWidthSpace.allMatches(text).length;
    if (beforeCount == afterCount) {
      return;
    }
    // 光标前最近的一个 \u200b 定界符；没有就不处理。
    final String before = text.substring(0, cursor);
    final int lastZwspBeforeCursor = before.lastIndexOf(kZeroWidthSpace);
    if (lastZwspBeforeCursor < 0) {
      return;
    }
    // 再往前找一个匹配的 \u200b，构成一对定界符包裹的块。
    final String beforeThatZwsp = text.substring(0, lastZwspBeforeCursor);
    final int blockStart = beforeThatZwsp.lastIndexOf(kZeroWidthSpace);
    if (blockStart < 0) {
      return;
    }
    final int blockEnd = lastZwspBeforeCursor + kZeroWidthSpace.length;
    final String newText = text.replaceRange(blockStart, blockEnd, '');
    text = newText;
    setCursorPosition(blockStart);
  }

  /// 在光标处插入一个表情（文字 + 紧跟一个零宽空格，作为一个不可拆分块）。
  ///
  /// 对应反汇编 `addEmoji`：insertStringToCursorPosition(emoji + "\u200b")。
  void addEmoji(String emoji) {
    insertStringToCursorPosition('$emoji$kZeroWidthSpace');
  }

  /// 插入一个 @ 提及块：`\u200b@昵称\u200b`，并记录 userId -> 昵称 的映射，供
  /// 发送消息时取出填充 proto `Content.at`。
  ///
  /// TODO(rebuild): 这是 0.4 节允许范围内、在反汇编证据（\u200b 定界块机制）之上的
  /// 合理扩展，不是反汇编直接证实的调用。
  void insertMention(String userId, String nickname) {
    _mentions[userId] = nickname;
    insertStringToCursorPosition(
      '$kZeroWidthSpace@$nickname$kZeroWidthSpace ',
    );
  }

  /// 把 [str] 插入到当前光标/选区位置。
  ///
  /// 对应反汇编 `insertStringToCursorPosition`：选区无效时整体替换 text；
  /// 否则替换选区内容，并把光标移动到插入内容末尾。
  void insertStringToCursorPosition(String str) {
    final TextSelection sel = selection;
    if (!sel.isValid) {
      final int oldLength = text.length;
      text = str;
      setCursorPosition(oldLength + str.length);
      return;
    }
    final int start = sel.start;
    final String newText = text.replaceRange(sel.start, sel.end, str);
    text = newText;
    setCursorPosition(start + str.length);
  }

  /// 把光标（折叠选区）移动到 [offset] 处。
  ///
  /// 对应反汇编 `setCursorPosition`：selection.copyWith(baseOffset: offset)。
  void setCursorPosition(int offset) {
    final int clamped = offset.clamp(0, text.length);
    selection = TextSelection.collapsed(offset: clamped);
  }

  /// 把当前文本里的 "\r" 统一替换成 "\n"。
  ///
  /// 对应 1.0.12+13 新增的反汇编方法 `replaceNewLine()`（见文件头部说明）。调用方
  /// （`InputMessageView` 文本框的 `onChanged`）只在 iOS 上调用这个方法；Android 不受
  /// 影响。文本不含 "\r" 时直接返回，不做任何操作（含一次 contains 判断，和反汇编一致）。
  void replaceNewLine() {
    if (!text.contains('\r')) {
      return;
    }
    final int previousOffset = selection.baseOffset;
    text = text.replaceAll('\r', '\n');
    setCursorPosition(previousOffset);
  }

  /// 把当前文本和提及记录都清空，通常在成功发送一条消息之后调用。
  void clearAll() {
    _mentions.clear();
    _previousText = '';
    clear();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    // 反汇编里这个方法只看到“整段文字用同一个 TextStyle 包一层 TextSpan”的证据
    // （没有按 @提及 分段上色的直接证据，见文件头部说明）。这里在不违反反汇编证据
    // 的前提下做了合理扩展：把 \u200b 包裹的 @提及块用强调色高亮，其余文字保持
    // 调用方传入的 [style]。
    final List<InlineSpan> children = <InlineSpan>[];
    final String value = text;
    int cursor = 0;
    for (final Match match in _mentionBlockPattern.allMatches(value)) {
      if (match.start > cursor) {
        children.add(TextSpan(text: value.substring(cursor, match.start)));
      }
      children.add(
        TextSpan(
          text: value.substring(match.start, match.end),
          style: style?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ) ??
              TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
      );
      cursor = match.end;
    }
    if (cursor < value.length) {
      children.add(TextSpan(text: value.substring(cursor)));
    }
    return TextSpan(style: style, children: children);
  }

  @override
  void dispose() {
    removeListener(_onListenText);
    super.dispose();
  }
}
