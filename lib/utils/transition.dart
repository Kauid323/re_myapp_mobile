import 'dart:async';

import 'package:flutter/widgets.dart';

/// 等当前路由的进入动画结束后再执行 [action]。
///
/// 进入新页面时，转场动画期间同时做网络请求、protobuf 解码、整列表重建会抢占
/// UI 线程导致掉帧；把这类重活推迟到动画结束（约 300ms）后执行。
/// 没有进入动画的路由（如首页）会立即执行。返回的函数用于在 dispose 时取消。
VoidCallback runAfterRouteTransition(BuildContext context, VoidCallback action) {
  final ModalRoute<dynamic>? route = ModalRoute.of(context);
  final Animation<double>? animation = route?.animation;
  if (animation == null ||
      animation.status == AnimationStatus.completed ||
      animation.status == AnimationStatus.dismissed) {
    action();
    return () {};
  }
  bool done = false;
  Timer? fallback;
  late final AnimationStatusListener listener;
  void finish() {
    if (done) return;
    done = true;
    animation.removeStatusListener(listener);
    fallback?.cancel();
    action();
  }

  listener = (AnimationStatus status) {
    if (status == AnimationStatus.completed) finish();
  };
  animation.addStatusListener(listener);
  // 动画被打断（例如又 push 了新页面）时的兜底，避免永远不加载。
  fallback = Timer(const Duration(milliseconds: 500), finish);
  return () {
    if (done) return;
    done = true;
    animation.removeStatusListener(listener);
    fallback?.cancel();
  };
}
