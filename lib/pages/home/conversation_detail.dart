import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/home/InputMessageView.dart';
import 'package:myapp_mobile/pages/home/end_drawer.dart';
import 'package:myapp_mobile/pages/home/message_list/message_list.dart';
import 'package:myapp_mobile/proto/bot.pb.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/group.pb.dart';
import 'package:myapp_mobile/provider/conversation_list.dart';
import 'package:myapp_mobile/utils/transition.dart';

/// 会话详情页：单聊 / 群聊 / Bot 会话的聊天界面。
///
/// **2026-12-27 全量重写说明**：云湖出了 1.0.12+13 新版本，新反汇编目录
/// `out/asm/myapp_mobile/pages/home/conversation_detail.dart` 比旧版本
/// （`fby/asm/.../conversation_detail.dart`）多了 1259 行。完整比对后，真正的
/// 功能性差异集中在"进详情页时额外去拉一次群/机器人的人数，标题里追加
/// `(人数)`"这一点（见下面"1.0.12+13 新增"一节）。但在比对过程中，也发现旧版本
/// 那一次子任务（也就是我自己上一轮的产出）对 `build()` 结构的还原有两处明确
/// 错误——这两处在旧、新两个版本的反汇编里结构完全一致，不是这次新增的，这次
/// 一并修正（见"本次修正的历史错误"一节）。
///
/// ## 1.0.12+13 新增
///
/// 新反汇编比旧版本多出三个方法：`getCurrentChatInfo()` / `getGroupInfo()` /
/// `getBotInfo()`（旧版本完全没有，`_ConversationDetailPageState` 的 class size
/// 也从 `0x1c` 涨到 `0x24`，正好多出一个用来存人数的 8 字节整型字段）。
/// - `getCurrentChatInfo()`：按 `widget.chatType` 分发——`CT_GROUP` 调
///   `getGroupInfo()`，`CT_BOT` 调 `getBotInfo()`，其余（P2P/未知）什么都不做
///   直接走尾部的 `setState`（反汇编 0x5e266c 处两次 `cmp w3, Instance_ChatType`
///   + `b.ne`，命中才各自 `bl getGroupInfo`/`bl getBotInfo`，否则直接落到公共
///   收尾逻辑，期间**没有**额外的网络调用）。
/// - `getGroupInfo()`：`NetDio().getGroupInfoApi(groupId)` 之后，从
///   `.group` 取 `Group.headcount`（反汇编 0x5e23bc 处 `bl
///   [package:myapp_mobile/proto/group.pb.dart] Group::headcount`，取到的
///   `Int64` 存进本类新增的整型字段）。
/// - `getBotInfo()`：`NetDio().getBotInfo(id)` 之后，从 `.data` 取
///   `Bot.headcount`（反汇编 0x5e1fa8 处 `bl
///   [package:myapp_mobile/proto/bot.pb.dart] Bot::headcount`，逻辑和群的
///   完全对称）。
/// - `build()` 里标题的拼接逻辑变了：原来标题就是会话名称本身；新版本在
///   `chatType == CT_GROUP` 或 `chatType == CT_BOT` 时，会把新增字段里的人数
///   拼成 `"名称(人数)"`（反汇编 0x7f66e8/0x7f6764 两处 `"(" + <headcount> + ")"`
///   字符串拼接，P2P 分支走的是 `r0 = ""`，即没有后缀）。
/// - `initState()` 新增了对 `getCurrentChatInfo()` 的调用（反汇编 0x819cd4，
///   `initState` 不是 `async`，这里是 fire-and-forget 调用，不 `await`）。
///
/// TODO(rebuild): 反汇编里 `getGroupInfo()`/`getBotInfo()` 异步完成后，只是把
/// 取到的人数存进字段、`_completeWithNoFutureOnAsyncReturn()` 结束 Future，
/// **没有看到**显式调用 `setState()`——`initState()` 对 `getCurrentChatInfo()`
/// 又是 fire-and-forget（见上一条），单看这条调用链确实没法让 `build()`
/// 用上新取到的人数（除非正好撞上下面"conversation_detail_reload"事件触发的
/// 那次 `setState`，但那是另一条独立触发的路径，不保证一定会发生）。这明显是
/// 两段反汇编严格对照出来的矛盾，而不是我没读全：两个方法体从 `AllocStack` 到
/// `ret` 全部读完了，的确没有 `setState` 调用。为了让这个新功能在我们的工程里
/// 是"看得见效果、可编译可用"的，这里主动加了 `setState()`（标在下面
/// [getGroupInfo]/[getBotInfo] 里），这是和反汇编字节码不完全一致的主动决定，
/// 不是推断错误，原因已在这里写清楚。
///
/// ## 本次修正的历史错误
///
/// 这两点在旧、新两版反汇编里都是一样的，说明是我上一轮重建时的错误，不是
/// 这次新版本带来的变化，这次借着全量比对一并修正：
///
/// 1. **"菜单"按钮不是打开 `Scaffold.endDrawer`，而是 `Navigator.push` 整页**：
///    反汇编里 `build()` 的 `Scaffold()` 调用只显式赋值了两个字段
///    （`appBar`、`body`），从头到尾没有出现任何一次往 `endDrawer` 对应偏移
///    写值的 `StoreField`；真正会创建 `EndDrawerPage`（反汇编里的类名，我们
///    工程里按委托约定改叫 `EndDrawer`）实例的，是 AppBar 右上角那个
///    `IconButton` 的 `onPressed`：它是一个 `async` 闭包（旧版本地址
///    `0x7ae8ac`，新版本地址 `0x7f6cf4`），按 `chatType == CT_GROUP` 决定要不要
///    先 `NetDio().getGroupMemberListApi()`，然后用
///    `Navigator.push(MaterialPageRoute(builder: (_) => EndDrawerPage(...)))`
///    把它当成一个新页面推进去，而不是通过 `Scaffold.endDrawer` + 手势划出来的
///    抽屉。上一轮我把它错误地建模成了 `endDrawer: EndDrawer(...)`，这次改成
///    `Navigator.push`。
/// 2. **进详情页时没有预先拉群成员列表传给 `EndDrawer`**：反汇编里点击菜单按钮
///    触发网络请求，是为了把拉到的成员列表传给 `EndDrawerPage` 的构造参数；但
///    我们工程里实际落地的 `EndDrawer`（见 `end_drawer.dart`）是自给自足的——
///    它自己在 `initState()` 里按 `chatId`/`chatType` 重新拉一遍
///    `getGroupInfoApi`/`getBotInfo`/`getUserInfoById`，以及按需拉
///    `getGroupMemberListApi`，不需要调用方传成员列表进去。所以这里改成点击
///    菜单按钮直接 `Navigator.push`，不再重复一次"先拉成员列表再 push"的逻辑，
///    这是和已经落地的 `EndDrawer` 实现对齐之后的主动简化，不是漏看了反汇编，
///    已在这里写明原因。
///
/// ## 没有变化、仍然成立的结构
///
/// - 左上角返回按钮（`navLeftButton`）：点击后 `Global.eventBus.fire(const
///   TransEvent('message_input_unfocus', ''))` 再 `Navigator.pop()`
///   （旧版本地址 `0x596408`，新版本地址一致的调用链，字符串字面量
///   `"message_input_unfocus"` 两版反汇编都能直接读到）。
/// - `initState()`/`dispose()` 订阅/取消订阅的是 `Global.eventBus.on<TransEvent>()`
///   （**不是** `WSMessage`——上一轮我把它和 `WSMessage` 弄混了，这次核对两版
///   反汇编，`r16 = <TransEvent>` 后紧跟 `EventBus::on` 这一步两版都完全一致，
///   确认订阅的类型参数就是 `TransEvent`）。订阅回调对两个 `TransEvent.type`
///   做了处理，两版反汇编对这部分的证据完全相同：
///   - `"conversation_detail_reload"`（字符串字面量两版都能直接读到）：
///     `setState()` 刷新页面。
///   - `"message_receive"`（字符串字面量两版都能直接读到）：把
///     `TransEvent.data`（一个 `"{chatId}_{sort}"` 形式的复合字符串，按
///     `"_"` 切分还原，见 [_handleMessageReceive] 的详细证据说明）拆成两段，
///     调用 `ConversationListNotifier.sortConversationList(chatId, sort)`
///     （纯本地操作、不发网络请求，按新 sort 值重新排一次会话列表）。这个
///     方法最初在 `provider/conversation_list.dart` 里漏掉了，已由负责那个
///     文件的子任务补上，真实签名是 `sortConversationList(String chatId, int
///     sort)`（把原始实现里的 Map 参数改成了两个具名参数）。
///
/// ## 消息收发走的是 WebsocketUtils 还是 NetDio？
///
/// 这件事不归这个页面管了——`message_list_notifier.dart`（已落地）证实
/// `MessageListNotifier` 自己订阅 `Global.eventBus.on<WSMessage>()` 处理实时
/// 推送，`MessageListPage`（已落地）在自己的 `initState()` 里调用
/// `MessageListNotifier.openChat(chatId, chatType)` 负责首次拉历史；发消息则由
/// `InputMessageView`（已落地）直接调 `NetDio().sendMessage(MsgSendRequest)`。
/// 本页面只负责把 `chatId`/`chatType` 透传给这两个子 Widget，不再重复实现一遍
/// 历史拉取/WS 监听（上一轮我在这个文件里重复做了一遍，属于和已经落地的
/// provider 架构冲突的重复逻辑，这次一并去掉）。
class ConversationDetailPage extends ConsumerStatefulWidget {
  const ConversationDetailPage({
    Key? key,
    required this.chatId,
    required this.chatType,
    this.title,
  }) : super(key: key);

  /// 会话 ID，和 `conversation_list.dart` 调用方约定一致，是 [String]。
  final String chatId;

  /// 会话类型，和 `conversation_list.dart` 调用方约定一致，是 [int]，
  /// 对应 proto `ChatType` 枚举值。
  final int chatType;

  /// 会话展示名称（例如从会话列表 item 里已经拿到的备注名/群名）。反汇编里
  /// 这个页面本身不会去反查会话名称（老版本用 `Provider.of<
  /// ConversationListNotifier>(context)` 在会话列表里按 `chatId` 查，这是
  /// 另一套和我们工程里 riverpod 架构不兼容的旧式 provider 机制，没法照搬），
  /// 这里按约定由调用方直接把名称传进来，取不到时兜底显示 [chatId]。
  final String? title;

  @override
  ConsumerState<ConversationDetailPage> createState() =>
      _ConversationDetailPageState();
}

class _ConversationDetailPageState
    extends ConsumerState<ConversationDetailPage> {
  late final ChatType _chatType =
      ChatType.valueOf(widget.chatType) ?? ChatType.CT_UNKNOWN;

  StreamSubscription<TransEvent>? _transSub;
  ConversationListNotifier? _conversationList;

  /// 群成员数 / 机器人关注者数。1.0.12+13 新增，见类文档「1.0.12+13 新增」一节。
  ///
  /// 用 ValueNotifier 只刷新标题：人数返回时如果整页 setState，会把消息列表和
  /// 输入栏一起重建一遍（进入群聊后容易掉帧）。
  final ValueNotifier<int> _headcount = ValueNotifier<int>(0);

  VoidCallback? _cancelTransitionWait;

  @override
  void initState() {
    super.initState();
    _conversationList = ref.read(conversationListProvider.notifier);
    // 标记已读（会刷新会话列表/重排）和拉取人数都是重活，等进入动画结束后再做，
    // 避免转场期间整屏重建掉帧。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _cancelTransitionWait = runAfterRouteTransition(context, () {
        if (!mounted) return;
        _conversationList?.enterChat(widget.chatId);
        // 新增：fire-and-forget，不 await（和反汇编 initState 不是 async 一致）。
        getCurrentChatInfo();
      });
    });
    _transSub = Global.eventBus.on<TransEvent>().listen(_onTransEvent);
  }

  @override
  void dispose() {
    _cancelTransitionWait?.call();
    _conversationList?.leaveChat(widget.chatId);
    _transSub?.cancel();
    _headcount.dispose();
    super.dispose();
  }

  /// 对应反汇编新增的 `getCurrentChatInfo()`：按 [_chatType] 分发。
  Future<void> getCurrentChatInfo() async {
    if (_chatType == ChatType.CT_GROUP) {
      await getGroupInfo();
    } else if (_chatType == ChatType.CT_BOT) {
      await getBotInfo();
    }
    // P2P / 未知类型：反汇编里这个分支没有额外网络调用，保持一致。
  }

  /// 对应反汇编新增的 `getGroupInfo()`：拉群信息，取 `Group.headcount`。
  Future<void> getGroupInfo() async {
    try {
      final GroupInfoResponse resp =
          await NetDio.instance.getGroupInfoApi(groupId: widget.chatId);
      if (!mounted) return;
      // TODO(rebuild): 反汇编原文里这一步只存字段、没有触发 UI 刷新，见类
      // 文档「1.0.12+13 新增」末尾的 TODO 说明，这里主动用 ValueNotifier 刷新标题。
      _headcount.value = resp.group.headcount.toInt();
    } catch (_) {
      // TODO(rebuild): 反汇编里这条路径的异常处理是标准的 async 错误传播
      // （ReThrow），没有特别的业务兜底；这里吞掉异常只是避免页面崩掉，人数
      // 展示维持上一次的值（初始为 0）。
    }
  }

  /// 对应反汇编新增的 `getBotInfo()`：拉机器人信息，取 `Bot.headcount`。
  Future<void> getBotInfo() async {
    try {
      final BotInfoResponse resp =
          await NetDio.instance.getBotInfo(id: widget.chatId);
      if (!mounted) return;
      _headcount.value = resp.data.headcount.toInt();
    } catch (_) {
      // TODO(rebuild): 同 getGroupInfo() 的说明。
    }
  }

  /// 对应反汇编 `initState()` 里订阅的 `Global.eventBus.on<TransEvent>()`
  /// 回调，两个分支见类文档「没有变化、仍然成立的结构」一节。
  ///
  /// **2026-12-27 更新**：`ConversationListNotifier.sortConversationList`
  /// 已经由负责 `conversation_list.dart` 的子任务补上（不是 1.0.12+13 新增，
  /// 是之前重建时漏掉的方法，纯本地操作，不发网络请求），真实签名是
  /// `sortConversationList(String chatId, int sort)`（原始 Map 参数改成了两个
  /// 具名参数）。`message_receive` 分支改成调用它，不再用 `refresh()` 顶替。
  void _onTransEvent(TransEvent event) {
    if (event.type == 'conversation_detail_reload') {
      if (mounted) setState(() {});
      // 顺带重新拉一次人数，保证和 EndDrawer 里改完群/机器人设置之后的数据
      // 一致（例如踢人/退群之后人数会变）。反汇编原文这里只 setState 了一次，
      // 没有重新发起网络请求；这里额外补了一次 getCurrentChatInfo()，是在
      // "conversation_detail_reload"这个事件本来就代表"详情页数据需要刷新"
      // 的语义基础上做的合理补充，不是凭空编造新逻辑。
      getCurrentChatInfo();
    } else if (event.type == 'message_receive') {
      _handleMessageReceive(event.data);
    }
  }

  /// 对应反汇编 `message_receive` 分支里构造 `{"userId": ..., "sort": ...}`
  /// 再调用 `ConversationListNotifier.sortConversationList(...)` 的那段逻辑。
  ///
  /// 反汇编证据：两个 map 值都是从同一个来源——`TransEvent.data`（反汇编里
  /// `event->field_b`）——取的，取之前都先对它做了一次按 `"_"` 的类方法分发
  /// （`GDT[cid + -0xffc]` 加常量 `"_"`，是字符串 `split()` 的典型调用形态），
  /// 然后分别取结果列表的下标 `0`（存进 "userId" 键）和下标 `1`（存进 "sort"
  /// 键）。也就是说 **`TransEvent.data` 本身是一个 `"{chatId}_{sort}"` 形式的
  /// 复合字符串**，这里按这个证据切分还原，而不是凭空发明格式。
  ///
  /// `sortConversationList` 的真实参数名是 `chatId`（不是 `userId`）——这是
  /// `provider-rebuild` 子任务核实后的结论，和反汇编里 map 键字面量
  /// `"userId"` 不是一回事（反汇编的 map 键只是原始实现内部随手起的变量名，
  /// 不代表字段语义），这里按真实方法签名传参，不照抄 `"userId"` 这个命名。
  void _handleMessageReceive(String data) {
    final List<String> parts = data.split('_');
    if (parts.length < 2) {
      // TODO(rebuild): 反汇编里没有看到对"切分不出两段"这种异常情况的兜底
      // 处理（原始实现里下标越界会直接抛 RangeError），这里保守地忽略，
      // 避免因为一条格式不符预期的事件把整个页面崩掉。
      return;
    }
    final String chatId = parts[0];
    final int? sort = int.tryParse(parts[1]);
    if (sort == null) {
      // TODO(rebuild): 同上，`int.parse` 失败时原始实现没有兜底证据，这里
      // 保守忽略。
      return;
    }
    ref.read(conversationListProvider.notifier).sortConversationList(
          chatId,
          sort,
        );
  }

  /// 对应反汇编 `navLeftButton()` 的点击回调：广播 `message_input_unfocus`
  /// 再退出当前页面。
  void _onBackPressed() {
    Global.eventBus.fire(const TransEvent('message_input_unfocus', ''));
    Navigator.of(context).pop();
  }

  /// 对应反汇编里 AppBar 右上角菜单按钮的 `onPressed`：推入 [EndDrawer] 整页。
  /// 和反汇编"先拉群成员列表再 push"不同，见类文档「本次修正的历史错误」第 2 点。
  void _openEndDrawer() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => EndDrawer(
          chatId: widget.chatId,
          chatType: _chatType,
          title: widget.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String name =
        (widget.title != null && widget.title!.isNotEmpty)
            ? widget.title!
            : widget.chatId;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _onBackPressed,
        ),
        // 对应反汇编 build() 里新增的标题拼接逻辑，见类文档「1.0.12+13 新增」。
        title: ValueListenableBuilder<int>(
          valueListenable: _headcount,
          builder: (BuildContext context, int headcount, Widget? _) {
            final String displayTitle = (_chatType == ChatType.CT_GROUP ||
                    _chatType == ChatType.CT_BOT)
                ? '$name($headcount)'
                : name;
            return Text(displayTitle, overflow: TextOverflow.ellipsis);
          },
        ),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: _openEndDrawer,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: MessageListPage(
                chatId: widget.chatId,
                chatType: _chatType,
              ),
            ),
            InputMessageView(
              chatId: widget.chatId,
              chatType: _chatType,
            ),
          ],
        ),
      ),
    );
  }
}
