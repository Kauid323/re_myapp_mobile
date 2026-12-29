// 本文件是基于反汇编 `main.dart`（已在前面调研阶段读取、追过调用链，见下方说明）
// 和 CONTRACT.md 第 8 节重建的 App 入口，不是对原 APK 的逐字节还原。
//
// 反汇编证据（`asm/myapp_mobile/main.dart`，文件很短，全部摘录过）：
// ```dart
// static void main() {
//   // r0 = ensureInitialized()
//   //     bl ...; [package:flutter/src/widgets/binding.dart] WidgetsFlutterBinding::ensureInitialized
//   // r0 = init()
//   //     bl ...; [package:myapp_mobile/common/global.dart] Global::init
//   ...
// }
// ```
// 即：`WidgetsFlutterBinding.ensureInitialized()` → `Global.init()`（await 其
// `Future`）→ `runApp(MyApp())`。`MyApp.build()` 反汇编里能确认的构造参数：
// `MaterialApp(navigatorObservers: [BotToastNavigatorObserver()],
// builder: BotToastInit(), theme: ThemeData(primarySwatch: ..., appBarTheme: ...),
// home: MyHomePage())`。

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:myapp_mobile/common/constants_colors.dart';
import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/pages/my_home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 对应反汇编 `Global::init` 调用——这是一个真实存在、已经在
  // `lib/common/global.dart` 落地的异步初始化（加载 SharedPreferences 里的
  // token/用户信息等），main() 里必须 await 完它再 runApp，否则 Global.token
  // 在第一帧读取时可能还是未初始化状态。
  await Global.init();
  runApp(const MyApp());
}

/// App 根 Widget。
///
/// 对应反汇编 `class MyApp extends StatelessWidget`（class id 可查，反汇编文本
/// 很短，`build()` 里能确认的三个构造参数见文件头注释）。
///
/// 整个 App 用 riverpod 的 [ProviderScope] 包裹——这是 CONTRACT.md 第 6 节要求
/// 的状态管理方案（`lib/provider/` 下的 `StateNotifierProvider` 们要在某处被
/// [ProviderScope] 包住才能用），反汇编本身因为不含 riverpod 内部细节看不出这层，
/// 但这是让已经落地的 provider 真正工作起来的必要前提，不是凭空加的。
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: '云湖',
        debugShowCheckedModeBanner: false,
        navigatorObservers: <NavigatorObserver>[BotToastNavigatorObserver()],
        builder: BotToastInit(),
        theme: ThemeData(
          primarySwatch: ChatColors.primaryColor,
          appBarTheme: AppBarTheme(
            backgroundColor: ChatColors.primaryColorValue,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
          ),
          useMaterial3: false,
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: <TargetPlatform, PageTransitionsBuilder>{
              TargetPlatform.android: SlidePageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.linux: SlidePageTransitionsBuilder(),
              TargetPlatform.windows: SlidePageTransitionsBuilder(),
              TargetPlatform.fuchsia: SlidePageTransitionsBuilder(),
            },
          ),
        ),
        // 对应反汇编 `home: MyHomePage()`：App 启动后的根路由页，由它自己
        // 根据 `Global.token` 决定展示登录页还是主界面（见 `pages/my_home.dart`）。
        home: const MyHomePage(),
      ),
    );
  }
}

/// 轻量版 iOS 式横滑转场：只保留从右滑入/滑出的位移动画。
///
/// 系统自带的 [CupertinoPageTransitionsBuilder] 会在每一帧额外绘制左侧边缘
/// 阴影（`_CupertinoEdgeShadowPainter`）并挂一层左侧边缘手势识别器，在 Android
/// 上进出页面时容易掉帧；这里保留相同的横滑观感，去掉阴影/视差/手势层。
/// iOS/macOS 仍用原生 Cupertino 转场以保留侧滑返回。
class SlidePageTransitionsBuilder extends PageTransitionsBuilder {
  const SlidePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // 用 Animatable.drive 而不是 CurvedAnimation：buildTransitions 每帧都会被
    // 重新调用，CurvedAnimation 构造时会往父动画挂状态监听且需要手动 dispose。
    final Animation<Offset> position = animation.drive(
      Tween<Offset>(
        begin: const Offset(1.0, 0.0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
    );
    return SlideTransition(position: position, child: child);
  }
}
