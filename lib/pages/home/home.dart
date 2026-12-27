// lib/pages/home/home.dart
//
// 基于 full.proto 协议定义和 asm/myapp_mobile/pages/home/home.dart 反汇编痕迹
// 重建，不是对原 APK 的逐字节还原。
//
// 反汇编证据：
// - `_HomePageState` 持有一个 `late ConversationListNotifier _conversationListNotifier`
//   字段，说明 HomePage 自己也会读取会话列表状态（这里用来计算未读数汇总）。
// - `build()` 里能看到 `AppBar()` 构造、一处 "搜索" 文本常量、一个 "•" 文本常量
//   （猜测是未读小红点），以及两处 `Instance_IconData`（具体图标枚举值反汇编里
//   看不到符号名，只有地址引用，无法精确还原是哪个 Icons.xxx）。
// - `initState`/生命周期里能看到对 `Global.eventBus` 多次 `.on<...>().listen(...)`
//   注册，事件名常量字符串明确：
//   "message_receive" / "message_receive_red_point" / "reload_conversation_list" /
//   "home_search_input_unfocus"。
// - **没有**看到 `TabController` / `BottomNavigationBar` / `PageView` /
//   `IndexedStack` 等任何底部 Tab 容器的痕迹字符串或 widget 分配调用。
//
// 偏差说明（与委托任务描述不一致之处，已在任务汇报里重复说明）：
// 委托描述里认为 HomePage 是"底部 Tab 容器：会话列表/通讯录/推荐/仪表盘"，但反汇编
// 证据明确显示 home.dart 就是"会话列表"这一个屏幕本身（AppBar + 会话列表 +
// 搜索框 + 事件监听），并不包含其它 Tab 页面的构造或路由痕迹，也没有任何
// `pages/contacts`、`pages/recommend`、`pages/dashboard` 的 import/symbol 引用。
// 按 CONTRACT.md 第 0.2 节"反汇编只读参考但禁止照抄语法"的要求，真正的结构性
// 事实（这里是"有没有底部 Tab"）应当以反汇编证据为准；因此这里将 HomePage 实现
// 为会话列表屏，真正的底部 Tab 容器交给 CONTRACT 第 7 节里提到的另一个文件
// `pages/my_home.dart`（不在本次任务范围内）去做。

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
  bool _searching = false;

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

  void _openAddFriend() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FriendAddPage()),
    );
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) {
        _searchController.clear();
        // 对应反汇编里能看到的 "home_search_input_unfocus" 事件广播。
        Global.eventBus.fire(const TransEvent('home_search_input_unfocus', ''));
      }
    });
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
      final HomeNotifier homeNotifier =
          legacy_provider.Provider.of<HomeNotifier>(context, listen: false);
      if (homeNotifier.totalUnreadCount != totalUnread) {
        homeNotifier.setTotalUnreadCount(totalUnread);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: '搜索',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onSubmitted: (String keyword) {
                  // TODO(rebuild): 反汇编里能确认存在 "home_search_input_unfocus"
                  // 事件，但搜索结果具体跳转到哪个页面无法在 home.dart 里定位到，
                  // 这里只做最小可用实现：收起搜索框，具体搜索结果 UI 留待后续。
                  Global.eventBus
                      .fire(const TransEvent('home_search_input_unfocus', ''));
                  setState(() => _searching = false);
                },
              )
            : const Text('会话'),
        actions: <Widget>[
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            tooltip: '搜索',
            onPressed: _toggleSearch,
          ),
          if (!_searching)
            IconButton(
              icon: const Icon(Icons.person_add_alt_1),
              tooltip: '寻找好友',
              onPressed: _openAddFriend,
            ),
        ],
      ),
      body: const ConversationListPage(),
    );
  }
}
