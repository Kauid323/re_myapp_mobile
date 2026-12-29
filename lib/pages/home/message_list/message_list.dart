import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/models/message.dart';
import 'package:myapp_mobile/pages/home/InputMessageView.dart' show ReplyToMessageEvent;
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/provider/message_list_notifier.dart';
import 'package:myapp_mobile/utils/transition.dart';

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
///
/// **2026-12-27 云湖 1.0.12+13 新版本核对结论（新反汇编
/// `out/asm/.../message_list.dart`，比旧版本 +581 行，已逐行比对方法
/// 列表：`initState`/`build`/`renderItem`/`renderItemRecalled`/
/// `renderItemRegular`/`isFriend`/`dispose` 这些具名方法本身字节数基本没变，
/// 真正膨胀的是其中一个匿名闭包，从 0x210 字节涨到 0x854 字节）**：
/// - 这个变大的闭包是 `renderItemRegular` 里长按消息弹出菜单的"选中某一项
///   之后做什么"的分发逻辑（按选中文本依次比较 `"复制全部"`/`"引用"`
///   （新增）/`"撤回"`），新增的正是"引用"这一支，逻辑和证据细节见
///   `popup_menu.dart` 顶部 2026-12-27 条目的完整说明。
/// - **这个文件本身不需要改代码**：原始实现把"菜单文案 -> 具体动作"的
///   switch 直接写在这个文件的匿名闭包里，而本工程的架构选择是把这部分
///   收敛进 `PopupMenu`（`popup_menu.dart`），`MessageListPage` 只负责
///   把 `onReply`/`onForward` 这类上层回调传下去，不自己判断菜单文案。
///   新增的"引用"功能因此完整体现在 `popup_menu.dart`（触发 `setParentId`）
///   和 `message_unit.dart`（渲染 `content.parent` 预览）两个文件里，不需要
///   在这个文件追加任何逻辑；这里只补一条说明，避免后续维护者以为这个文件
///   被遗漏。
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
  VoidCallback? _cancelHistoryWait;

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
            loadRemote: false,
          ),
    );
    // 首次历史消息等转场动画结束后再拉，避免动画期间做网络/解码/整列表重建。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _cancelHistoryWait = runAfterRouteTransition(context, _loadHistory);
    });
  }

  /// 拉取当前会话最新一页历史（仅在仍是本页面会话时）。
  void _loadHistory() {
    if (!mounted) return;
    final MessageListNotifier notifier = ref.read(messageListProvider.notifier);
    if (notifier.currentChatId != widget.chatId) return;
    notifier.loadHistory(
      chatId: widget.chatId,
      chatType: widget.chatType,
    );
  }

  @override
  void didUpdateWidget(covariant MessageListPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 同一个 `MessageListPage` 实例被复用来显示不同会话时（理论上不常见，
    // 因为调用方通常是每个会话单独 push 一个新的 ConversationDetailPage），
    // 也要重新切换当前会话，避免还停留在旧会话的消息列表上。
    if (oldWidget.chatId != widget.chatId) {
      _cancelHistoryWait?.call();
      ref.read(messageListProvider.notifier).openChat(
            widget.chatId,
            widget.chatType,
          );
    }
  }

  @override
  void dispose() {
    _cancelHistoryWait?.call();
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
    // 跨子任务对齐（2026-12-27）：真正的"记录被引用消息"逻辑已经由
    // `PopupMenu._quote()` 直接调用
    // `ref.read(messageListProvider.notifier).setParentId(...)` 完成（见
    // `popup_menu.dart`），这个回调只在那之后触发。
    //
    // 补上这里本来缺失的一环：`InputMessageView.dart` 新增的引用预览条是
    // 靠监听 `Global.eventBus.on<ReplyToMessageEvent>()` 来决定"要不要显示
    // 预览条"的（见该文件 `ReplyToMessageEvent` 的说明），如果这里什么都不
    // 做，`setParentId()` 虽然把数据存对了，但预览条永远不会跳出来——
    // 点"引用"会显得像没反应。这里把事件 fire 出去，接上这最后一环。
    Global.eventBus.fire(ReplyToMessageEvent(chatId: widget.chatId, message: item));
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
              // ListView.builder 默认已经给每个 item 加了 RepaintBoundary，
              // 这里不用再包一层。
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
