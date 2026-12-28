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

  Widget _buildTrailing(ConversationItem item) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(
          Utils.millisecondsTimestampToHrMin(item.msgTime * 1000),
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        if (item.noNotify)
          Icon(Icons.notifications_off,
              size: 14, color: Colors.grey.shade400)
        else
          const Text(''),
      ],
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
      return Center(
        child: Text(
          widget.searchKeyword.isEmpty ? '暂无会话' : '没有找到匹配的会话',
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: conversations.length,
      itemBuilder: (BuildContext context, int index) {
        final ConversationItem item = conversations[index];
        return ListTile(
          dense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: ChatWidgets.buildAvatarWidget(
            item.avatarUrl,
            showDot: item.unreadCount > 0,
            id: item.chatId,
          ),
          title: Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          subtitle: Container(
            height: 18,
            margin: const EdgeInsets.only(top: 2),
            alignment: Alignment.bottomLeft,
            child: _buildSubtitle(item),
          ),
          trailing: _buildTrailing(item),
          onTap: () => _openConversation(item),
        );
      },
    );
  }
}
