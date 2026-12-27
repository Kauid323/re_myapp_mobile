import 'package:flutter/material.dart';

/// 聊天气泡的小三角尖角画笔。
///
/// 对应反汇编 `pages/home/message_list/triangle_painter.dart` 中的
/// `class TrianglePainter extends CustomPainter`（class id 2562, size 0x30）。
///
/// **反汇编证据**：
/// - 构造函数固定 `AllocatePaintStub` 出一个 `Paint()` 实例保存到字段
///   `_paint`；紧接着对 `Paint` 底层 `ByteData` 写入 `style=0`
///   （对应 `PaintingStyle.fill`，枚举值 0）、`strokeWidth`
///   （`d0=10.0` 经 `fcvt s1,d0` 写进去）等字段。
/// - 构造函数里还通过比较具名参数表里的字符串字面量 `"isInverted"`
///   取出一个 bool 值（取不到则默认为 `false`），以及若干个来自调用方
///   的 `double` 参数（寄存器 x4/x5/d0 搬运顺序表明除了颜色外还有宽高/
///   位置相关的入参，但没有变量名注释，无法确定其确切形参名）。
/// - `paint()` 方法体里反复出现 `10.0`、`20.0`、`2.0`、`8.0` 这几个字面量，
///   并对 `size.width`/`size.height` 做比较分支（`fcmp` + `b.le`），再用
///   `Path.moveTo`/`Path.lineTo` 画出一条三角形路径，说明原始实现是"按
///   `CustomPainter.paint(canvas, size)` 给的尺寸，画一个贴着气泡边缘的
///   小三角形"。反汇编把浮点运算拆成了大量基本块，无法在不猜测的前提下
///   逐字节还原每个分支的精确坐标，所以下面的 [paint] 实现是基于上述证据
///   （三角形颜色由外部传入、`isInverted` 决定朝向、`paint`
///   用 `size.width`/`size.height` 画三角形）重建的语义等价实现，不是逐
///   字节还原。
class TrianglePainter extends CustomPainter {
  TrianglePainter({
    required this.color,
    this.isInverted = false,
  });

  /// 三角形颜色；调用方应该传入和气泡背景一致的颜色，让三角形看起来像是
  /// 气泡边缘延伸出来的尖角。
  final Color color;

  /// 三角形朝向：false 时尖角朝左（贴在气泡左侧，用于对方发送的消息），
  /// true 时尖角朝右（贴在气泡右侧，用于自己发送的消息）。对应反汇编构造
  /// 函数里的具名参数 `isInverted`。
  final bool isInverted;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final Path path = Path();
    if (!isInverted) {
      // 尖角朝左：贴在气泡左侧。
      path
        ..moveTo(size.width, 0)
        ..lineTo(0, size.height / 2)
        ..lineTo(size.width, size.height)
        ..close();
    } else {
      // 尖角朝右：贴在气泡右侧。
      path
        ..moveTo(0, 0)
        ..lineTo(size.width, size.height / 2)
        ..lineTo(0, size.height)
        ..close();
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant TrianglePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.isInverted != isInverted;
  }
}
