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
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart' as legacy_provider;

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/check_version.dart';
import 'package:myapp_mobile/pages/launch.dart';
import 'package:myapp_mobile/pages/login.dart';
import 'package:myapp_mobile/pages/home/home.dart' show HomePage;
import 'package:myapp_mobile/pages/contacts/mail_list.dart' show MailListPage;
import 'package:myapp_mobile/pages/recommend/recommend.dart' show RecommendPage;
import 'package:myapp_mobile/pages/dashboard/dashboard.dart' show DashboardPage;
import 'package:myapp_mobile/provider/home_notifier.dart' show HomeNotifier;
import 'package:myapp_mobile/proto/user.pb.dart' show User, UserInfoResponse;
import 'package:myapp_mobile/utils/websocket.dart' show WebsocketUtils;

/// 跨子任务对接（2026-12-27）：`pages/dashboard/` 那批文件（`dashboard.dart`/
/// `edit_user_avatar.dart`/`edit_user_info.dart`）在新版反汇编里确认新增了
/// 一个 `AsyncValue<User>` 类型的 Riverpod provider（反汇编里能看到
/// `<AsyncValue<User>>` 这个具体的 TypeArguments），用来替代它们原来各自
/// 手动调用 `getUserInfoApi()` 再用 `setState` 刷新的写法；它们按约定的名字
/// `userProvider` 直接 import 自本文件。
///
/// 本文件原有的 `_loadUserInfoAndConnect()`（对应反汇编
/// `getUserInfoApi().then((resp) { Global.userInfo = resp.user;
/// Websocket2().initWebsocket(); })`）改为去读这个 provider 的
/// `.future`，而不是另起一次独立的网络请求——避免同一个接口在应用启动时
/// 被调用两次（一次是本文件的"进主界面就拉用户信息"，一次是
/// `DashboardPage` 的 `ref.watch(userProvider)`）。`Global.userInfo` 的赋值
/// 挪进了 provider 本体，保持"只要 userProvider 被读取过一次，
/// Global.userInfo 就跟着更新"这个旧行为不变。
final userProvider = FutureProvider<User>((ref) async {
  final UserInfoResponse response = await NetDio.instance.getUserInfoApi();
  Global.userInfo = response.user;
  Global.setAvatarUrl(response.user.userId, response.user.avatarUrl);
  return response.user;
});

/// App 启动后的根路由页：决定进 [LoginPage] 还是主界面 [HomePage]。
///
/// 对应反汇编 `pages/my_home.dart` 里的
/// `class MyHomePage extends StatefulWidget`（class id 2341，const
/// constructor），`createState()` 返回 `_MyHomePageState`
/// （`extends __MyHomePageState&State&WidgetsBindingObserver`，也就是混入了
/// `WidgetsBindingObserver`）。这大概率就是 `main.dart` 里 `MaterialApp.home`
/// 指向的入口页。
class MyHomePage extends ConsumerStatefulWidget {
  const MyHomePage({super.key});

  @override
  ConsumerState<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends ConsumerState<MyHomePage> with WidgetsBindingObserver {
  bool _checkingVersion = false;
  bool _loadUserInfoRequested = false;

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
  void didChangeAppLifecycleState(AppLifecycleState state) {
    Global.appLifecycleState = state;
    if (state == AppLifecycleState.resumed &&
        Global.token.isNotEmpty &&
        _loadUserInfoRequested) {
      WebsocketUtils().ensureConnected();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// 对应反汇编里的 `_MyHomePageState::checkNewVersion`：调
  /// `NetDio().checkNewVersion()`，有新版本时弹出 [CheckVersionPage]。
  ///
  /// 【结构修正】`CheckVersionPage.build()` 直接返回的是一个 `Dialog`（新旧两版
  /// 反汇编里都能看到最终分配的是 `Dialog` 对象，而不是整页 `Scaffold`），所以
  /// 这里改用 `showDialog` 弹出，而不是 `Navigator.push` 成一个新路由——之前
  /// 用 `Navigator.push` 没有反汇编依据，是按任务描述里"检查更新弹窗"的字面
  /// 意思猜的实现方式，这次借着同步 check_version.dart 的改动一并修正。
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
      await showDialog<void>(
        context: context,
        // CheckVersionPage 本身不拦截返回手势（反汇编里没有看到
        // WillPopScope/PopScope 之类的逻辑），是否允许点击遮罩关闭交给这里
        // 的 barrierDismissible 控制。
        barrierDismissible: !result.forceDismissGuard,
        builder: (_) => CheckVersionPage(
          desc: result.desc,
          latestVersion: result.latestVersion,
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
    // 反汇编：token 为空字符串时直接返回。
    if (Global.token.isEmpty) {
      debugPrint('未登录');
      // 1.0.12+13 新增 `pages/launch.dart`（LaunchPage，欢迎页）：反汇编里这里
      // 原本返回的 `Instance_LoginPage` 在新版本换成了 `Instance_LaunchPage`——
      // 未登录时先看欢迎页，用户点"加入我们"/"登录"才进 LoginPage。旧版本
      // （1.0.4）没有这一步，直接到 LoginPage。
      return const LaunchPage();
    }
    // 反汇编：token 非空时，**不等待** `getUserInfoApi()` 返回就直接同步构建
    // 主界面；网络请求挂一个 `.then()` 异步回调去更新 `Global.userInfo`
    // 并启动 WebSocket 连接。之前这里用 `FutureBuilder` 等拉完用户信息才
        // 渲染界面，这个结构在新旧两版反汇编里都没有证据支持，是凭感觉加的，
    // 已改正为"立即显示主界面、用户信息异步补上"这个真实写法。
    // 反汇编里这是 `build` 里的 `.then` 写法，但本类会因为版本检查等 setState
    // 多次 rebuild；加个标志避免重复请求用户信息/重复调用 connect。
    if (!_loadUserInfoRequested) {
      _loadUserInfoRequested = true;
      _loadUserInfoAndConnect();
    }
    // HomeNotifier 是旧版 package:provider 的 ChangeNotifier——home.dart
    // 内部用 `Provider.of<HomeNotifier>(context)` 读它（legacy_provider
    // 别名），这里补上对应的 ChangeNotifierProvider 包裹，否则 HomePage
    // 一旦被选中就会直接抛 ProviderNotFoundException 崩溃。
    // ConversationListNotifier 是 riverpod StateNotifier（见
    // provider/conversation_list.dart 的全局 conversationListProvider），
    // main.dart 顶层的 ProviderScope 已经能覆盖到，不需要再包一层。
    return legacy_provider.ChangeNotifierProvider<HomeNotifier>(
      create: (_) => HomeNotifier(),
      child: const TabbarWidget(),
    );
  }

  /// 对应反汇编里 `getUserInfoApi().then((UserInfoResponse resp) {
  /// Global.userInfo = resp.user; Websocket2().initWebsocket(); })`。
  ///
  /// 这里是之前重建时漏掉的真实缺口：`WebsocketUtils().connect()`（对应
  /// 反汇编里合并前的 `Websocket2().initWebsocket()`）这个方法本身早就按
  /// 反汇编证据完整实现了（见 `utils/websocket.dart`），但从来没有任何地方
  /// 真正调用过它——也就是说 WebSocket 长连接实际上从未建立，消息推送/
  /// 已读同步等依赖 WS 的功能全部不会生效。现在补上这个调用点。
  ///
  /// **2026-12-27 更新**：原来这里直接 `NetDio.instance.getUserInfoApi()`
  /// 自己发一次请求；现在 `pages/dashboard/` 那批文件新增了 `userProvider`
  /// （见文件顶部），同样会在首次被读取时发出这个请求。为避免应用启动时
  /// 同一个接口被独立调用两次，这里改成读 `userProvider.future`——
  /// provider 内部已经把 `Global.userInfo = response.user` 做掉了，拿到
  /// 结果后只需要再接上 WebSocket 连接。
  void _loadUserInfoAndConnect() {
    ref.read(userProvider.future).then((_) {
      debugPrint('getUserInfoApi');
      WebsocketUtils().connect();
    }).catchError((Object e) {
      // 用户信息拉取失败时不建立 WS，下次 build 允许重试。
      _loadUserInfoRequested = false;
    });
  }
}

/// App 主界面的底部 Tab 容器：会话 / 通讯录 / 推荐 / 我。
///
/// 反汇编证据（`asm/myapp_mobile/pages/my_home.dart`，class id 2340
/// `TabbarWidget` / class id 1839 `_TabbarWidgetState`）：
/// - `_TabbarWidgetState` 构造函数里按顺序把 4 个页面存进一个
///   `List<Widget>`：`HomePage` / `MailListPage` / `RecommendPage` /
///   `DashboardPage`（地址 0x553220~0x553250 四次 StoreField，顺序确凿）。
/// - `build()` 用这个列表构造 `IndexedStack`（当前选中页用 `field_13` 这个
///   int 索引，初始值 0，见构造函数 `r3->field_13 = 0`），下面搭了一个
///   `BottomNavigationBar`，4 个 `BottomNavigationBarItem`，`onTap` 回调更新
///   索引（地址 0x7b3e04 起）。
/// - 4 个 tab 的文案和图标码点能在 `objs.txt` 里直接读到（`Obj!IconData`
///   字面量，`MaterialIcons` 字体）：
///   - "会话" icon 0xf1c6（对应 HomePage，语义上也是唯一说得通的配对——
///     会话列表就是进 App 看到的那个页面）
///   - "通讯录" icon 0xf26e（对应 MailListPage，该类所在目录就是
///     `pages/contacts/`）
///   - "推荐" icon 0xe5fa（对应 RecommendPage）
///   - "我" icon 0xe48d（对应 DashboardPage，设置/个人中心页）
///   这里按页面类名和 Tab 文案的语义对应关系配对，不是按 objs.txt 里几个
///   `BottomNavigationBarItem` 对象的堆地址顺序猜的——之前在
///   `common_behavior.dart` 的 `TargetPlatform` 分组上吃过"地址顺序≠声明
///   顺序"的亏，这次改用更可靠的语义匹配，不重蹈覆辙。
///   图标码点直接用 `IconData(..., fontFamily: 'MaterialIcons')` 精确还原，
///   不猜测对应的 `Icons.xxx` 具名常量。
class TabbarWidget extends StatefulWidget {
  const TabbarWidget({super.key});

  @override
  State<TabbarWidget> createState() => _TabbarWidgetState();
}

class _TabbarWidgetState extends State<TabbarWidget> {
  static const List<Widget> _pages = <Widget>[
    HomePage(),
    MailListPage(),
    RecommendPage(),
    DashboardPage(),
  ];

  static const List<BottomNavigationBarItem> _items = <BottomNavigationBarItem>[
    BottomNavigationBarItem(
      icon: Icon(IconData(0xf1c6, fontFamily: 'MaterialIcons')),
      label: '会话',
    ),
    BottomNavigationBarItem(
      icon: Icon(IconData(0xf26e, fontFamily: 'MaterialIcons')),
      label: '通讯录',
    ),
    BottomNavigationBarItem(
      icon: Icon(IconData(0xe5fa, fontFamily: 'MaterialIcons')),
      label: '推荐',
    ),
    BottomNavigationBarItem(
      icon: Icon(IconData(0xe48d, fontFamily: 'MaterialIcons')),
      label: '我',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // 当前选中的 Tab 下标用 HomeNotifier.currentTabIndex（已经在
    // provider/home_notifier.dart 里按 CONTRACT.md 第 6 节建好了，但此前
    // 一直没有真正的消费方），而不是本地 State 字段——这样以后别的页面
    // 想跳回"会话"Tab，直接改这个 notifier 的值就行，不需要再找
    // TabbarWidget 的 State。
    final HomeNotifier homeNotifier = legacy_provider.Provider.of<HomeNotifier>(context);
    return Scaffold(
      body: IndexedStack(
        index: homeNotifier.currentTabIndex,
        alignment: AlignmentDirectional.topStart,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: _items,
        currentIndex: homeNotifier.currentTabIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (int index) => homeNotifier.currentTabIndex = index,
      ),
    );
  }
}

/// `checkNewVersion` 接口需要的平台标识；反汇编未能确认具体取值
/// （"android"/"ios" 还是别的字符串），这里按业界惯例推断。
// TODO(rebuild): 如果后续在别的文件里看到真实的平台字符串常量，需要同步改过来。
String defaultTargetPlatformName() {
  return defaultTargetPlatform.name;
}
