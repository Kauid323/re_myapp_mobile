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
/// `TargetPlatform` 分组（objs.txt 字面量反查地址 8ad0e1/8ad0c1/8ad0a1 =
/// linux/macOS/windows，8ad141/8ad121/8ad101 = android/fuchsia/iOS）：命中
/// Windows/macOS/Linux 构造自定义 RawScrollbar（桌面平台），命中
/// Android/Fuchsia/iOS 原样返回 child（移动平台）。
///
/// TODO(rebuild): fadeDuration/timeToFade/pressDuration 三个 Duration 的毫秒数
/// 未能确认，反汇编只有常量池对象引用、无规律可查，用 Flutter 默认值占位。
class CommonScrollBarBehavior extends ScrollBehavior {
  const CommonScrollBarBehavior();

  /// 自定义 RawScrollbar 的平台分组：Windows/macOS/Linux（见类注释）。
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
    // 第二组（Android/Fuchsia/iOS）及未命中情况，原样返回 child。
    return child;
  }
}
