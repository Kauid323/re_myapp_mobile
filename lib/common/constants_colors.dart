import 'package:flutter/material.dart';

/// 对应反汇编 `common/constants_colors.dart` 中的 `abstract class ChatColors`
/// （class id 602）。
///
/// **主题色数值和 CONTRACT.md 不一致，已按反汇编实际机器码为准**：
/// 反汇编 `primaryColor()` 里精确的取值指令是
/// ```
/// mov  x1, #0x74f4            // 低 16 位 = 0x74F4
/// movk x1, #0xff90, lsl #16   // 高 16 位 = 0xFF90
/// ```
/// 拼起来是 `0xFF9074F4`，换算成十进制正好是反汇编注释里写的
/// `4287657204`（可以反向验证：0xFF9074F4 = 4287657204，算式见下方）。
/// 而 CONTRACT.md 第 4 节给的是 `0xFF90F474`——把 "74F4" 写成了
/// "F474"，两个字节顺序反了。这里以从机器码精确算出来的
/// `0xFF9074F4` 为准，没有照抄 CONTRACT 里的笔误。
///
/// 原始 `Map<int, Color>(10)` swatch 的具体 10 档色值是内联在常量池里的
/// 对象引用，文本反汇编只显示 `Map<int, Color>(10)` 这个类型名和长度，
/// 没有展开具体的键值对，所以那 10 档色值没法逐一还原，用标准算法从
/// 上面这个基准色派生。
abstract class ChatColors {
  /// 主题色基准值。见上方关于和 CONTRACT.md 数值不一致的说明。
  static const Color primaryColorValue = Color(0xFF9074F4);

  /// 主题色 MaterialColor（供 ThemeData.primarySwatch 等需要色阶的地方使用）。
  static final MaterialColor primaryColor =
      _createMaterialColor(primaryColorValue);

  // TODO(rebuild): 反汇编中 Map<int, Color>(10) 的具体 10 档色值未能还原，
  // 下面是标准的"从单一颜色派生 MaterialColor"算法，不保证和原 App 的色阶
  // 完全一致；如果以后能拿到原始资源（例如设计稿或其它页面里硬编码的具体
  // shade 色值），应替换成真实数据。
  static MaterialColor _createMaterialColor(Color color) {
    const List<double> strengths = <double>[
      .05,
      .1,
      .2,
      .3,
      .4,
      .5,
      .6,
      .7,
      .8,
      .9,
    ];
    final Map<int, Color> swatch = <int, Color>{};
    final int r = color.red;
    final int g = color.green;
    final int b = color.blue;
    for (final double strength in strengths) {
      final double ds = 0.5 - strength;
      swatch[(strength * 1000).round()] = Color.fromRGBO(
        r + ((ds < 0 ? r : (255 - r)) * ds).round(),
        g + ((ds < 0 ? g : (255 - g)) * ds).round(),
        b + ((ds < 0 ? b : (255 - b)) * ds).round(),
        1,
      );
    }
    return MaterialColor(color.value, swatch);
  }
}
