import 'package:flutter/material.dart';

/// 对应反汇编 `component/common_behavior.dart` 中的
/// `CommonScrollBarBehavior extends ScrollBehavior`（class id 1238），只覆写了
/// `buildScrollbar` 这一个方法。
///
/// **和委托任务描述的出入，需要特别说明**：委托任务描述里推测这个文件"看起来像是
/// 一个 mixin 或工具类，封装常见交互行为，比如长按菜单、下拉刷新的公共逻辑"，但
/// 实际反汇编里**只有**这一个 `ScrollBehavior` 子类、**只有** `buildScrollbar` 一个
/// 方法体，完全没有看到任何长按菜单 / 下拉刷新相关的类或方法痕迹。按 CONTRACT.md
/// 0.4 节的要求（"尽量合理推断，无法确定的不要编造成已确认的原始行为"），这里只按
/// 反汇编里真实存在的内容重建，不去臆造任务描述里猜测、但反汇编查无实据的长按菜单/
/// 下拉刷新逻辑。如果后续确实需要这类通用交互行为，应该新开文件实现，不要塞进这个类
/// 让它名不副实。
///
/// `buildScrollbar()` 反汇编里能读出的真实控制流：
/// 1. 先取 `getPlatform(context)`。
/// 2. 命中第一组 3 个 `TargetPlatform` 常量时，构造一个样式化的 `RawScrollbar`：
///    `radius = Radius.circular(3)`、`thickness = 6`、`minThumbLength = 18`，
///    还设置了 3 个 `Duration` 字段和 `notificationPredicate`、`mainAxisMargin` /
///    `crossAxisMargin`（都是 0）。
/// 3. 否则命中第二组 3 个 `TargetPlatform` 常量时，直接原样返回 `child`
///    （不包任何 Scrollbar）。
/// 4. 两组都没命中则同样返回 `child`（反汇编里这条分支是 `mov x0, NULL` 后
///    直接 `ret`，对应 Dart 里 `ScrollBehavior.buildScrollbar` 默认返回类型是
///    `Widget`，这里按"不包装、原样显示"处理，不强行返回不符合类型的 null）。
///
/// 二次复核修正：6 个 `TargetPlatform` 分组上一轮改错了方向。
///
/// 上一轮只看到反汇编文本里的 `Obj!TargetPlatform@<heap地址>` 常量池引用，凭"6 个
/// 地址完全连续、等距 0x20 排列"推测它们是 enum 规范实例按**声明顺序从低地址到高
/// 地址**连续分配（android→windows 递增），这个假设的方向反了。
///
/// 这一轮用新发现的堆对象字面量转储 `objs.txt` 逐个核对了这 6 个地址的真实
/// `Super!_Enum { off_8: int, off_10: "<name>" }` 字面量（已独立核实，不是直接照抄
/// 委托方给的结论）：
/// ```
/// 8ad0a1: 0x5 "windows"    8ad0c1: 0x4 "macOS"     8ad0e1: 0x3 "linux"
/// 8ad101: 0x2 "iOS"        8ad121: 0x1 "fuchsia"   8ad141: 0x0 "android"
/// ```
/// 即地址从低到高对应的实际是 **enum 值从大到小**（windows→android 递减），和上一轮
/// 假设的方向正好相反。用这份真实对照表重新反查当初在反汇编里记录的两组地址：
/// - 第一组（命中后构造下面这个自定义 `RawScrollbar`）三个地址是 `8ad0e1`(linux) /
///   `8ad0c1`(macOS) / `8ad0a1`(windows)，即 **Windows / macOS / Linux**（桌面平台）；
/// - 第二组（原样返回 `child`，不包装）三个地址是 `8ad141`(android) / `8ad121`(fuchsia)
///   / `8ad101`(iOS)，即 **Android / Fuchsia / iOS**（移动平台）。
/// 也就是说真实分组其实是"桌面定制滚动条样式、移动触屏平台保留系统默认滚动手势"——
/// 和最早按社区惯例写的分组一致，上一轮基于地址连续性方向的"修正"改反了，这一轮已经
/// 用 `objs.txt` 里的字面量枚举值改回来。
///
/// TODO(rebuild): 3 个 `Duration` 字段（`fadeDuration`/`timeToFade`/`pressDuration`
/// 对应位置）的具体毫秒数复核后依然确认读不出来——反汇编里对应位置只有
/// `Obj!Duration@<heap地址>` 常量池对象引用，没有像上面 `TargetPlatform` 那样的连续
/// 地址排列规律可以反查，且 AOT 快照不会在文本反汇编里展开 Duration 内部的
/// int64 微秒字段，这确实是 AOT 编译裁掉的信息，不是读取范围不够。维持用 Flutter
/// 默认 `Scrollbar` 常见惯用值占位。
class CommonScrollBarBehavior extends ScrollBehavior {
  const CommonScrollBarBehavior();

  /// 反汇编里命中后会构造自定义 `RawScrollbar` 的平台分组。
  ///
  /// 已用 `objs.txt` 里的 `TargetPlatform` 字面量枚举值确认为
  /// Windows / macOS / Linux（桌面平台，见类注释），上一轮基于地址连续性方向推断的
  /// "Android / Fuchsia / iOS" 是错的，已改回来。
  static const Set<TargetPlatform> _customScrollbarPlatforms =
      <TargetPlatform>{
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
  };

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final TargetPlatform platform = getPlatform(context);
    if (_customScrollbarPlatforms.contains(platform)) {
      return RawScrollbar(
        controller: details.controller,
        radius: const Radius.circular(3),
        thickness: 6,
        minThumbLength: 18,
        // TODO(rebuild): 下面三个 Duration 的具体毫秒数反汇编文本不可读，用的是
        // Flutter 默认 Scrollbar 的惯用值占位。
        fadeDuration: const Duration(milliseconds: 300),
        timeToFade: const Duration(milliseconds: 600),
        pressDuration: Duration.zero,
        notificationPredicate: defaultScrollNotificationPredicate,
        mainAxisMargin: 0,
        crossAxisMargin: 0,
        child: child,
      );
    }
    // 第二组平台（已用 objs.txt 字面量确认为 Android / Fuchsia / iOS，见类注释）
    // 以及任何未命中的情况，都原样返回 child，不包装任何 Scrollbar。
    return child;
  }
}
