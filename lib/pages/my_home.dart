// 本文件是基于已落地真实文件（common/global.dart、net/apis.dart、
// proto/user.pb.dart）和 Dart AOT 反汇编痕迹（asm/myapp_mobile/pages/my_home.dart）
// 重建的可编译实现，不是对原 APK 的逐字节还原。反汇编注释/汇编片段均未照抄，
// 只提取了：类名（MyHomePage/_MyHomePageState，mixin
// WidgetsBindingObserver）、调试打印文案（"_MyHomePageState build"/"未登录"）、
// 反汇编里能确认的真实控制流——`build()` 先判断 `Global.token` 是否为空字符串
// （`""`）：为空直接返回一个 `LoginPage` 实例；不为空则调用
// `NetDio().getUserInfoApi()` 拉取用户信息，并挂了 `ConversationListNotifier`/
// `HomeNotifier` 两个 Provider——以及反汇编里能看到的
// `_MyHomePageState::checkNewVersion` 方法名（具体调用的是
// `NetDio().checkNewVersion()`，见 CONTRACT.md 第 2 节 + 已落地的
// `net/apis.dart`）。
//
// TODO(rebuild): `lib/provider/conversation_list.dart` 的
// `ConversationListNotifier` 和 `lib/provider/home_notifier.dart` 的
// `HomeNotifier`（CONTRACT.md 第 6 节）、`lib/pages/home/home.dart` 的
// `HomePage`（CONTRACT.md 第 7 节）截至本文件编写时都还没有落地，属于其它子
// 任务的范围。按任务说明"按名字 import"的要求，这里先按约定的类名/路径
// import；在那些文件真正落地之前，本文件单独编译会报 "找不到文件"，等对应
// 任务完成后即可直接编译通过，不需要再改 my_home.dart。

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:package_info_plus/package_info_plus.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/check_version.dart';
import 'package:myapp_mobile/pages/login.dart';
// TODO(rebuild): pages/home/home.dart（HomePage）是另一个子任务的产出，
// 截至本文件编写时尚未落地，这里先按约定路径/类名引用。
import 'package:myapp_mobile/pages/home/home.dart' show HomePage;

/// App 启动后的根路由页：决定进 [LoginPage] 还是主界面 [HomePage]。
///
/// 对应反汇编 `pages/my_home.dart` 里的
/// `class MyHomePage extends StatefulWidget`（class id 2341，const
/// constructor），`createState()` 返回 `_MyHomePageState`
/// （`extends __MyHomePageState&State&WidgetsBindingObserver`，也就是混入了
/// `WidgetsBindingObserver`）。这大概率就是 `main.dart` 里 `MaterialApp.home`
/// 指向的入口页。
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  bool _checkingVersion = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 反汇编 `didChangeAppLifecycleState` 方法体是空壳（直接 return null），
    // 没能还原真实业务逻辑；这里保留 observer 挂载但不在其中做具体处理，
    // 留给以后有真实证据时再补。
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _checkNewVersion();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// 对应反汇编里的 `_MyHomePageState::checkNewVersion`：调
  /// `NetDio().checkNewVersion()`，有新版本时弹出 [CheckVersionPage]。
  Future<void> _checkNewVersion() async {
    if (_checkingVersion) return;
    _checkingVersion = true;
    try {
      final PackageInfo info = await PackageInfo.fromPlatform();
      final CheckVersionResult? result = await CheckVersionChecker.check(
        platform: defaultTargetPlatformName(),
        versionCode: info.buildNumber.isNotEmpty
            ? info.buildNumber
            : info.version,
      );
      if (result == null || !mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CheckVersionPage(
            desc: result.desc,
            latestVersion: result.latestVersion,
            downloadUrl: result.downloadUrl,
            forceUpdate: result.forceUpdate,
          ),
          fullscreenDialog: true,
        ),
      );
    } catch (e) {
      // TODO(rebuild): 反汇编未能确认检查更新失败时的具体 UI 反馈，这里按
      // "静默失败、只打日志" 的最小可用实现处理，不打扰正常登录/首页流程。
      debugPrint('checkNewVersion failed: $e');
    } finally {
      _checkingVersion = false;
    }
  }

  /// 对应反汇编里能确认的调试打印 "_MyHomePageState build"。
  @override
  Widget build(BuildContext context) {
    debugPrint('_MyHomePageState build');
    debugPrint(Global.token);
    // 反汇编：token 为空字符串时直接返回 LoginPage。
    if (Global.token.isEmpty) {
      debugPrint('未登录');
      return const LoginPage();
    }
    // 反汇编：token 非空时拉取用户信息，再构建主界面。
    return FutureBuilder<void>(
      future: _loadUserInfo(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          // token 可能已过期/失效：退出登录并回到 LoginPage。
          return const LoginPage();
        }
        // TODO(rebuild): 反汇编里 `_MyHomePageState.build` 在拉取完用户信息
        // 之后，还用 `ChangeNotifierProvider<ConversationListNotifier>` /
        // `ChangeNotifierProvider<HomeNotifier>` 包了一层，但这两个
        // provider 类（CONTRACT.md 第 6 节）截至本文件编写时还没有落地，
        // 这里先直接返回 HomePage，等 provider 文件就位后应该在外面补上这
        // 两层 Provider 包裹（参考反汇编证据：`_CreateInheritedProvider` +
        // `ChangeNotifierProvider` 各出现两次，分别对应这两个 notifier）。
        return const HomePage();
      },
    );
  }

  Future<void> _loadUserInfo() async {
    final response = await NetDio.instance.getUserInfoApi();
    Global.userInfo = response.user;
  }
}

/// `checkNewVersion` 接口需要的平台标识；反汇编未能确认具体取值
/// （"android"/"ios" 还是别的字符串），这里按业界惯例推断。
// TODO(rebuild): 如果后续在别的文件里看到真实的平台字符串常量，需要同步改过来。
String defaultTargetPlatformName() {
  return defaultTargetPlatform.name;
}
