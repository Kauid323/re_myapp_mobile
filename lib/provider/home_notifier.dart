// 本文件是基于 CONTRACT.md 第 6 节的约定 + Dart AOT 反汇编痕迹
// （asm/myapp_mobile/provider/home_notifier.dart）重建的首页全局状态管理层，不是对原
// APK 的逐字节还原。
//
// 反汇编证据说明：
// 1. `HomeNotifier` 的构造函数是反汇编里唯一能看到的方法体，里面明确分配并存了一个
//    `ScrollController()`（见文件末尾任务汇报），这是本类目前唯一能从反汇编直接确认
//    的业务字段。
// 2. 构造函数里另外对几个字段写了初值 `0`，但结合 `HomeNotifier` 的 class size/field
//    offset（0x28，自身字段从 0x24 开始，刚好只够放下一个指针大小的字段）来看，那几个
//    写 0 的字段落在"基类"（`ConversationListNotifier extends Object with
//    ChangeNotifier`，这是原始 App 里的一个独立 ChangeNotifier 基类，和 Flutter 自带
//    `ChangeNotifier` 的内部计数/标志位字段刚好对上）的内存区间里，**不是**
//    `HomeNotifier` 自己的业务字段（比如 Tab 索引、未读数）。也就是说，CONTRACT.md 第 6
//    节描述的"首页 Tab 索引、总未读数等全局状态"在这份反汇编里找不到直接证据，是按
//    CONTRACT.md + 委托任务的业务描述做的合理推断实现，下面用 TODO 标注清楚。
// 3. 原始继承链是 `HomeNotifier extends ConversationListNotifier`（一个独立的
//    ChangeNotifier 基类，和 riverpod 版 `ConversationListNotifier` 只是同名），
//    这里按 CONTRACT.md 第 6 节明确要求的 `ChangeNotifier`（配合 `provider` 包的
//    `ChangeNotifierProvider`）实现，不引入反汇编里那个额外的基类——语义上
//    `HomeNotifier` 直接继承 `ChangeNotifier` 已经足够，不影响对外 API。

import 'package:flutter/material.dart';

/// 首页全局状态：Tab 索引、总未读数、首页列表的滚动位置。
///
/// 对应 CONTRACT.md 第 6 节要求的 `HomeNotifier extends ChangeNotifier`
/// （搭配 `package:provider` 的 `ChangeNotifierProvider` 在 `main.dart`/`my_home.dart`
/// 里注入）。
class HomeNotifier extends ChangeNotifier {
  /// 首页列表的滚动控制器，对应反汇编构造函数里确认分配的 `ScrollController()`。
  final ScrollController scrollController = ScrollController();

  /// 当前选中的底部 Tab 下标。
  ///
  /// TODO(rebuild): 反汇编构造函数里没有看到专门存 Tab 索引的字段（见文件开头
  /// 第 2 点），这里按 CONTRACT.md 第 6 节的业务描述加上，默认选中第 0 个 Tab。
  int _currentTabIndex = 0;

  int get currentTabIndex => _currentTabIndex;

  set currentTabIndex(int value) {
    if (_currentTabIndex == value) return;
    _currentTabIndex = value;
    notifyListeners();
  }

  /// 首页角标用的总未读数。
  ///
  /// TODO(rebuild): 同上，反汇编没有留下这个字段的直接证据。这里**不**在本类内部
  /// 订阅 `Global.eventBus` 自己累加未读数——`provider/conversation_list.dart`
  /// 里的 `ConversationListNotifier` 已经维护了每条会话精确的 `unreadCount`，
  /// 如果这里再对着 WebSocket 推送独立计数，会和"从会话列表汇总"的结果互相打架
  /// （断线重连、消息错过等场景很容易对不上）。设计上让页面层在
  /// `ref.listen(conversationListProvider, ...)` 时把汇总结果通过
  /// [setTotalUnreadCount] 写回来，保持唯一数据来源。
  int _totalUnreadCount = 0;

  int get totalUnreadCount => _totalUnreadCount;

  /// 由页面层在监听会话列表变化时调用，传入所有会话 `unreadCount` 的汇总值。
  void setTotalUnreadCount(int value) {
    if (_totalUnreadCount == value) return;
    _totalUnreadCount = value;
    notifyListeners();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }
}
