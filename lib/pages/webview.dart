// lib/pages/webview.dart
//
// 1.0.12+13 新增文件，基于 Dart AOT 反汇编痕迹
// （out/asm/myapp_mobile/pages/webview.dart）重建，不是对原 APK 的逐字节还原。
//
// 反汇编证据：
// - `WebViewCustom extends StatefulWidget`（class id 2468，const constructor），
//   两个字段 `url`/`title`（构造函数里先后 StoreField 到 field_b/field_f，对应
//   两个必填具名参数，字段名按调用方 `WebViewCustom(url: ..., title: ...)` 的
//   语义推断——反汇编本身没有字段名符号，但调用点传入的是
//   "https://yunhu.jwzhd.com/support/..." 和 "隐私政策"/"用户协议" 这两类值，
//   分别对应网址和页面标题，语义明确）。
// - `WebViewCustomState.initState()`：`Platform.isAndroid` 为真时设置
//   `WebView.platform = SurfaceAndroidWebView()`，这是 webview_flutter 3.x
//   系列官方文档推荐的 Android 初始化写法。
// - `WebViewCustomState.build()`：`Scaffold(appBar: AppBar(title: Text(widget.title)),
//   body: WebView(...))`。`WebView` 构造时反汇编里能直接读到的字段值：
//   `javascriptMode` = `JavascriptMode.unrestricted`（objs.txt 枚举值 0x1）、
//   `initialMediaPlaybackPolicy` = `AutoMediaPlaybackPolicy.require_user_action_for_all_media_types`
//   （枚举值 0x0，这也是该参数的默认值）、`debuggingEnabled` = false、
//   `backgroundColor` = `Color(0x00000000)`（透明）、另外两个布尔字段按偏移量
//   推断为 `gestureNavigationEnabled: true`、`zoomEnabled: true`（反汇编里
//   field_3b=false/field_3f=true/field_47=true 这几个布尔量具体对应哪个具名
//   参数无法从文本精确区分，这里按 WebView 构造函数默认值语义最常见的组合
//   实现，不保证逐参数precise还原）。
// - `onWebViewCreated` 回调：把 `WebViewController` 存进一个
//   `Completer<WebViewController>`（field_13 是 late 的 `Completer`），这是
//   webview_flutter 3.x 官方示例代码的标准写法（留着控制器以便后续调用
//   `loadUrl`/`goBack` 等，这里虽然没有看到后续调用点，但保留这个 completer
//   字段本身有反汇编依据，不是我们加的）。

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// 通用 WebView 页面：登录页的"用户协议"/"隐私政策"等需要展示一个网页的场景
/// 共用这个页面，`url`/`title` 由调用方指定。
class WebViewCustom extends StatefulWidget {
  const WebViewCustom({super.key, required this.url, required this.title});

  final String url;
  final String title;

  @override
  State<WebViewCustom> createState() => WebViewCustomState();
}

class WebViewCustomState extends State<WebViewCustom> {
  final Completer<WebViewController> _controller =
      Completer<WebViewController>();

  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid) {
      WebView.platform = SurfaceAndroidWebView();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: WebView(
        initialUrl: widget.url,
        javascriptMode: JavascriptMode.unrestricted,
        gestureNavigationEnabled: true,
        zoomEnabled: true,
        debuggingEnabled: false,
        backgroundColor: const Color(0x00000000),
        initialMediaPlaybackPolicy:
            AutoMediaPlaybackPolicy.require_user_action_for_all_media_types,
        onWebViewCreated: (WebViewController controller) {
          _controller.complete(controller);
        },
      ),
    );
  }
}
