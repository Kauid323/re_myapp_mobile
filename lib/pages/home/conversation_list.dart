// lib/pages/home/conversation_list.dart
//
// 基于 full.proto 协议定义和 asm/myapp_mobile/pages/home/conversation_list.dart
// 反汇编痕迹重建，不是对原 APK 的逐字节还原。
//
// 反汇编证据：
// - `ConversationListPage extends StatefulWidget`，对应的 State 类里持有
//   `late ConversationListNotifier _conversationListNotifier`。
// - `build()` 内部一个匿名闭包 `[closure] ListView <anonymous closure>(dynamic,
//   BuildContext, ConversationListNotifier, Widget?)`，说明外层用了类似
//   `Consumer<ConversationListNotifier>` / riverpod 的构建器模式，列表项用
//   `ListView.builder` + `ListTile`（反汇编里能看到 `AllocateListTileStub`）。
// - 字符串常量 `"[@你]"`，说明某条会话被 @ 时，摘要文本前面会加上这个前缀。
// - `Navigator::push` 后紧跟 `AllocateConversationDetailPageStub ->
//   ConversationDetailPage`，说明点击一行会 push 到 `ConversationDetailPage`。
// - `Global.eventBus` 广播 `"home_search_input_unfocus"`（空字符串 data）和监听
//   `"conversation_list_reload"`。
//
// 偏差说明：CONTRACT.md 第 7 节要求这个文件里的列表行用 `Cell` 组件渲染（而不是
// 反汇编里原始的 `ListTile`），这是跨子任务统一约定的组件签名，这里遵照 CONTRACT
// 使用 `Cell`，不是反汇编原样的 `ListTile`。

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/component/cell.dart';
import 'package:myapp_mobile/pages/home/conversation_detail.dart';
import 'package:myapp_mobile/provider/conversation_list.dart';
import 'package:myapp_mobile/utils/utils.dart';

/// 会话列表页面（对应反汇编 `ConversationListPage` / `_ConversationListPageState`）。
class ConversationListPage extends ConsumerStatefulWidget {
  const ConversationListPage({Key? key, this.searchKeyword = ''})
      : super(key: key);

  /// 非空时只展示匹配的会话（见 `pages/home/home.dart` 常驻搜索框，对应
  /// 反汇编 `ConversationListNotifier::searchConversationSortList`）。
  final String searchKeyword;

  @override
  ConsumerState<ConversationListPage> createState() =>
      _ConversationListPageState();
}

class _ConversationListPageState extends ConsumerState<ConversationListPage> {
  StreamSubscription<TransEvent>? _eventSub;

  @override
  void initState() {
    super.initState();
    // 对应反汇编里监听 "conversation_list_reload" / "conversation_detail_reload"
    // 事件后触发重新拉取/重绘的逻辑。
    _eventSub = Global.eventBus.on<TransEvent>().listen((TransEvent event) {
      if (event.type == 'conversation_list_reload' ||
          event.type == 'conversation_detail_reload') {
        if (mounted) setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    // 跨子任务对齐（2026-12-27）：`provider/conversation_list.dart` 真实落地后，
    // `ConversationListNotifier.refresh()` 确实存在（和这里原先的"假设+dynamic
    // 调用+吞掉 NoSuchMethodError"的防御写法命中了同一个方法名），直接正常调用
    // 即可，不需要再用 `dynamic` 绕过类型检查。
    await ref.read(conversationListProvider.notifier).refresh();
  }

  void _openConversation(ConversationItem item) {
    // `ConversationDetailPage.chatType` 是 `int`（反汇编原始类型，`chat-core`
    // 子任务内部再用 `ChatType.valueOf()` 转回枚举，见 conversation_detail.dart
    // 顶部文档）；`ConversationItem.chatType` 是 proto `ChatType` 枚举，这里用
    // `.value` 转成 int，不是直接传枚举。
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConversationDetailPage(
          chatId: item.chatId,
          chatType: item.chatType.value,
          title: item.name,
        ),
      ),
    );
  }

  Widget _buildSubtitle(ConversationItem item) {
    final bool isAt = item.isAt;
    final String content = item.lastContent;
    if (!isAt) {
      return Text(
        content,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.grey),
      );
    }
    // 对应反汇编里的 "[@你]" 字符串常量：被 @ 的会话在摘要前加这个前缀并高亮。
    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: const TextStyle(color: Colors.grey),
        children: <InlineSpan>[
          const TextSpan(
            text: '[@你] ',
            style: TextStyle(color: Colors.redAccent),
          ),
          TextSpan(text: content),
        ],
      ),
    );
  }

  Widget _buildTrailing(ConversationItem item) {
    final int unread = item.unreadCount;
    final bool noNotify = item.noNotify;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(
          Utils.millisecondsTimestampToHrMin(item.msgTime * 1000),
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        if (unread > 0)
          noNotify
              ? Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.grey,
                    shape: BoxShape.circle,
                  ),
                )
              : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    unread > 99 ? '99+' : '$unread',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<ConversationItem> all = ref.watch(conversationListProvider);
    final List<ConversationItem> conversations =
        widget.searchKeyword.isEmpty
            ? all
            : ref
                .read(conversationListProvider.notifier)
                .searchConversationSortList(widget.searchKeyword);

    if (conversations.isEmpty) {
      return RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: <Widget>[
            const SizedBox(height: 120),
            Center(
              child: Text(
                widget.searchKeyword.isEmpty ? '暂无会话' : '没有找到匹配的会话',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: conversations.length,
        itemBuilder: (BuildContext context, int index) {
          final ConversationItem item = conversations[index];
          return Cell(
            leading: ChatWidgets.buildAvatarWithSizeWidget(item.avatarUrl, 48),
            title: item.name,
            titleStyle: const TextStyle(fontWeight: FontWeight.w500),
            subtitle: _buildSubtitle(item),
            trailing: _buildTrailing(item),
            onTap: () => _openConversation(item),
          );
        },
      ),
    );
  }
}
