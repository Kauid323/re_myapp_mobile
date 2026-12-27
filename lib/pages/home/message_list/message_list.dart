import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:myapp_mobile/models/message.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/provider/message_list_notifier.dart';

import 'message_unit.dart';

/// 消息列表页面。
///
/// 对应反汇编 `pages/home/message_list/message_list.dart` 中的
/// `MessageListPage` / `_MessageListPageState`（class id 2370 / 1870）。
///
/// **反汇编证据**：
/// - `_MessageListPageState` 有 `initState()`、`build()`、`dispose()`，以及
///   三个渲染辅助方法 `_renderItem()` / `_renderItemRecalled()` /
///   `_renderItemRegular()`：`_renderItem()` 先判断消息是否撤回，分流到
///   “撤回提示条”（`_renderItemRecalled`，纯文字 + `Instance_TextStyle`，
///   能看到两处 `Text` 常量和居中排列的 `Row`）和“正常气泡”
///   （`_renderItemRegular`，内部能看到 `Instance_ChatType` 的比较，说明
///   群聊/私聊在这一层也会影响渲染细节，比如是否显示发送者昵称）两个
///   分支。
/// - `dispose()` 是显式实现的（不是继承自基类的默认空实现），符合“页面销毁
///   时需要清理滚动监听/订阅”的预期。
///
/// **本文件的重建方式**：CONTRACT.md 第 6/7 节约定 `MessageUnit` 是独立的
/// Widget，承担单条消息的渲染职责（包括 `item.isRecall` 时的撤回展示），
/// 所以这里不在列表层再重复实现一次“撤回 vs 正常”的分流 Widget（避免和
/// `MessageUnit` 职责重叠、产生两套不一致的撤回样式），而是把反汇编里
/// `_renderItem` 的“按撤回状态分流”这个行为下沉到 `MessageUnit` 内部，
/// 列表层只负责：用 `messageListProvider(chatId)` 拿数据、`ListView.builder`
/// 反向渲染（最新消息在底部）、滚动到顶部时调用
/// `MessageListNotifier.loadMore()` 分页加载历史消息。这是和反汇编结构
/// 不完全一致的地方，已在这里注明原因。
class MessageListPage extends ConsumerStatefulWidget {
  const MessageListPage({
    Key? key,
    required this.chatId,
    required this.chatType,
  }) : super(key: key);

  final String chatId;
  final ChatType chatType;

  @override
  ConsumerState<MessageListPage> createState() => _MessageListPageState();
}

class _MessageListPageState extends ConsumerState<MessageListPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // 跨子任务对齐（2026-12-27）：`message_list_notifier.dart` 真实落地后，
    // `messageListProvider` 是单例（不是 `.family`），`state` 始终是"当前打开
    // 会话"的消息列表，要显示哪个会话靠 `MessageListNotifier.openChat` 切换，
    // 不是像本文件最初假设的那样按 chatId 分别持有一份 provider state。
    // 进入本页面时先切换到本页面对应的会话。
    Future<void>.microtask(
      () => ref.read(messageListProvider.notifier).openChat(
            widget.chatId,
            widget.chatType,
          ),
    );
  }

  @override
  void didUpdateWidget(covariant MessageListPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 同一个 `MessageListPage` 实例被复用来显示不同会话时（理论上不常见，
    // 因为调用方通常是每个会话单独 push 一个新的 ConversationDetailPage），
    // 也要重新切换当前会话，避免还停留在旧会话的消息列表上。
    if (oldWidget.chatId != widget.chatId) {
      ref.read(messageListProvider.notifier).openChat(
            widget.chatId,
            widget.chatType,
          );
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// `ListView` 用 `reverse: true` 让最新消息显示在底部，这时候“滚动到顶部
  /// 查看更早的历史消息”对应的是滚动位置接近 `maxScrollExtent`。
  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final ScrollPosition position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      ref.read(messageListProvider.notifier).loadMoreHistory();
    }
  }

  void _handleResend(MessageItem item) {
    // TODO(rebuild): 反汇编中重发消息的触发链路为空壳，这里只预留回调
    // 位置；具体重发（重新调用 NetDio.sendMessage 并替换本地消息状态）
    // 的业务逻辑留给 MessageListNotifier 实现，不在本文件里猜测。
  }

  void _handleReply(MessageItem item) {
    // TODO(rebuild): 引用/回复消息的具体交互（例如把 item 挂到输入框上方
    // 的引用条）在反汇编里没有对应证据，这里只预留回调位置。
  }

  void _handleForward(MessageItem item) {
    // TODO(rebuild): 转发消息需要打开会话选择页，这里只预留回调位置。
  }

  @override
  Widget build(BuildContext context) {
    final List<MessageItem> messages = ref.watch(messageListProvider);

    // 跨子任务对齐（2026-12-27）：`MessageListPage` 是嵌在
    // `conversation_detail.dart` 的 `Scaffold.body` 里的消息列表区域（外层
    // 已经有自己的 `AppBar`），这里不应该再包一层 `Scaffold`/`AppBar`，
    // 否则会在聊天页面里出现两个标题栏；本文件原先误加了一层 `Scaffold`，
    // 已改成直接返回列表内容本身。
    return messages.isEmpty
        ? const Center(child: Text('暂无消息'))
        : ListView.builder(
            controller: _scrollController,
            reverse: true,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: messages.length,
            itemBuilder: (BuildContext context, int index) {
              // reverse:true 时 itemBuilder 的 index 0 对应列表视觉上的
              // “最底部”，也就是最新一条消息；而 [messages] 本身是按时间
              // 正序排列（旧的在前、新的在后），所以这里要从后往前取。
              final MessageItem item = messages[messages.length - 1 - index];
              return MessageUnit(
                key: ValueKey<String>(
                  item.msgId.isNotEmpty
                      ? item.msgId
                      : '${item.sendTime}_${item.senderId}',
                ),
                item: item,
                onResend: _handleResend,
                onReply: _handleReply,
                onForward: _handleForward,
              );
            },
          );
  }
}
