// lib/pages/home/home.dart
//
// 基于 full.proto 协议定义和 asm/myapp_mobile/pages/home/home.dart 反汇编痕迹
// 重建，不是对原 APK 的逐字节还原。
//
// 反汇编证据：
// - `_HomePageState` 持有一个 `late ConversationListNotifier _conversationListNotifier`
//   字段，说明 HomePage 自己也会读取会话列表状态（这里用来计算未读数汇总）。
// - `build()` 调用两个独立方法 `navRightButton()`（返回单个 Icon+IconButton+
//   Padding+Align，图标用 `objs.txt` 里能直接读到的 `IconData(0xe047,
//   MaterialIcons)` —— 就是 `Icons.add`，点击后 `Navigator.push` 到
//   `AddFriendRequestPage`，对应已重建的 `FriendAddPage`）和 `_buildLeftSearch()`
//   （内部真的分配了一个 `TextField()`，`onSubmitted` 调用
//   `ConversationListNotifier::searchConversationSortList(keyword)`）。
// - `AppBar()` 构造时传入的具名参数只有 `actions` 和 `elevation`（反汇编参数
//   描述符 `[0, 0x4, 0x4, 0x2, "actions", 0x3, "elevation", 0x2, null]`），
//   `elevation` 字面量是 `0.0`；`title` 位置传的是一个**编译期常量 `Text`
//   实例**（`Obj!Text@8a6431`），不是会随状态切换成 `TextField` 的东西——
//   之前的实现把"搜索框"和"标题"做成了同一个可切换组件，并且右侧放了两个
//   图标（搜索开关 + 加好友），这两点都和反汇编证据不符：搜索框是
//   `_buildLeftSearch()` 单独构建的常驻控件，标题是固定文案，右侧只有
//   `navRightButton()` 这一个按钮。已按证据改正。
// - `initState`/生命周期里能看到对 `Global.eventBus` 多次 `.on<...>().listen(...)`
//   注册，事件名常量字符串明确：
//   "message_receive" / "message_receive_red_point" / "reload_conversation_list" /
//   "home_search_input_unfocus"。
// - **没有**看到 `TabController` / `BottomNavigationBar` / `PageView` /
//   `IndexedStack` 等任何底部 Tab 容器的痕迹字符串或 widget 分配调用——这是
//   指 home.dart 这一个文件本身；真正的底部 Tab 容器在 `pages/my_home.dart`
//   反汇编里（`TabbarWidget`/`_TabbarWidgetState`，之前被漏读，现已在
//   `my_home.dart` 里补上）。
//
// 偏差说明（与委托任务描述不一致之处，已在任务汇报里重复说明）：
// 委托描述里认为 HomePage 是"底部 Tab 容器：会话列表/通讯录/推荐/仪表盘"，但反汇编
// 证据明确显示 home.dart 就是"会话列表"这一个屏幕本身（AppBar + 会话列表 +
// 搜索框 + 事件监听），并不包含其它 Tab 页面的构造或路由痕迹，也没有任何
// `pages/contacts`、`pages/recommend`、`pages/dashboard` 的 import/symbol 引用。
// 真正的底部 Tab 容器就是上面提到的 `my_home.dart` 里的 `TabbarWidget`。

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as legacy_provider;

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/pages/home/conversation_list.dart';
import 'package:myapp_mobile/pages/home/friend_add_page.dart';
import 'package:myapp_mobile/proto/conversation.pb.dart';
import 'package:myapp_mobile/provider/conversation_list.dart';
import 'package:myapp_mobile/provider/home_notifier.dart';

/// 会话列表屏幕（对应反汇编 `_HomePageState`）。
///
/// 用 [ConsumerStatefulWidget] 而不是普通 [StatefulWidget]，是因为需要在
/// `build()` 里用 `ref.watch(conversationListProvider)` 读取会话列表去汇总
/// 未读数（对应反汇编里 `_HomePageState._conversationListNotifier` 字段的
/// 存在证据），再写回 [HomeNotifier.totalUnread] 供其它地方（比如外层 Tab
/// 容器的未读角标）使用。
class HomePage extends ConsumerStatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  /// 搜索框当前的关键字；非空时 [ConversationListPage] 只展示匹配的会话。
  String _searchKeyword = '';

  StreamSubscription<TransEvent>? _eventSub;

  @override
  void initState() {
    super.initState();
    // 对应反汇编里对 Global.eventBus 的多个 .on<...>().listen(...) 注册。
    // 反汇编中这些事件的 payload 类型是动态对象，没法逐字还原成强类型事件类，
    // 这里统一用 [TransEvent]（见 common/global.dart）承载事件名 + 附加数据，
    // 是一个语义等价、可编译的实现。
    _eventSub = Global.eventBus.on<TransEvent>().listen((TransEvent event) {
      switch (event.type) {
        case 'message_receive':
        case 'message_receive_red_point':
        case 'reload_conversation_list':
          if (mounted) setState(() {});
          break;
        default:
          break;
      }
    });
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// 对应反汇编 `navRightButton()` 的点击回调：`Navigator.push` 到
  /// `AddFriendRequestPage`（已重建为 [FriendAddPage]）。
  void _openAddFriend() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FriendAddPage()),
    );
  }

  void _onSearchChanged(String value) {
    setState(() => _searchKeyword = value);
  }

  void _onSearchSubmitted(String keyword) {
    // 对应反汇编里能看到的 "home_search_input_unfocus" 事件广播。
    FocusScope.of(context).unfocus();
    Global.eventBus.fire(const TransEvent('home_search_input_unfocus', ''));
  }

  @override
  Widget build(BuildContext context) {
    // 汇总未读数并同步给 HomeNotifier（ChangeNotifier，来自 package:provider），
    // 供外层 Tab 容器类页面显示未读角标使用。
    //
    // 跨子任务对齐（2026-12-27）：真实落地的 `provider/conversation_list.dart`
    // 里 `conversationListProvider` 的 state 是 `List<ConversationItem>`
    // （一层 UI 包装，暴露 `unreadCount` 等已经转换好的 `int`/`bool` getter），
    // 不是 proto 的 `ConversationListResponseConversationItem` 本身，这里改用
    // 真实的 `ConversationItem` 类型。
    final List<ConversationItem> conversations =
        ref.watch(conversationListProvider);
    final int totalUnread = conversations.fold<int>(
      0,
      (int sum, ConversationItem item) => sum + item.unreadCount,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final HomeNotifier homeNotifier =
          legacy_provider.Provider.of<HomeNotifier>(context, listen: false);
      if (homeNotifier.totalUnreadCount != totalUnread) {
        homeNotifier.setTotalUnreadCount(totalUnread);
      }
    });

    return Scaffold(
      // title 是固定文案、居中（反汇编里 title 传的是编译期常量 Text 实例，
      // 不会随状态切换；centerTitle 这个布尔本身反汇编读不出来，但用户直接
      // 确认过真机上标题是居中的，这里按直接观察到的真实表现设置，比按平台
      // 默认值瞎猜更可靠）。elevation 字面量 0.0 有反汇编依据。
      appBar: AppBar(
        title: const Text('会话'),
        centerTitle: true,
        elevation: 0,
        actions: <Widget>[
          // 对应反汇编 navRightButton()：只有这一个按钮，图标码点 0xe047
          // （objs.txt）直接还原，不猜测对应的具名 Icons.xxx 常量（不同
          // Flutter 版本的 Material Icons 字体码点可能不一致，直接用
          // IconData 更可靠）。
          IconButton(
            icon: const Icon(IconData(0xe047, fontFamily: 'MaterialIcons')),
            tooltip: '添加好友',
            onPressed: _openAddFriend,
          ),
        ],
      ),
      // 搜索框是 _buildLeftSearch() 单独构建的常驻控件，在标题栏下面，不是
      // 标题栏本身的一部分、也不需要点按钮才出现。反汇编里 onSubmitted 调用
      // 的是 ConversationListNotifier.searchConversationSortList(keyword)，
      // 这里透传给 ConversationListPage 做本地过滤展示；具体过滤规则反汇编
      // 方法体是空壳，没能确认，按"名称或最近消息包含关键字"这个最通用的
      // 实现，见 provider/conversation_list.dart 里的方法注释。
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '搜索',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                filled: true,
                fillColor: Colors.grey.shade100,
                // 修正（2026-12-27，真实反馈 + 反汇编核实）：反汇编里现场构造的
                // EdgeInsets 四个字段是 10.0 / 0.0 / 10.0 / 0.0，即
                // horizontal:10, vertical:0——之前写反了（写成只有垂直方向
                // 10），多出来的纵向内边距就是搜索框看起来偏大的真正原因。
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: _onSearchChanged,
              onSubmitted: _onSearchSubmitted,
            ),
          ),
          Expanded(
            child: ConversationListPage(searchKeyword: _searchKeyword),
          ),
        ],
      ),
    );
  }
}
