// lib/pages/home/InputMessageView.dart
//
// 重建自反汇编 asm/myapp_mobile/pages/home/InputMessageView.dart（约 1 万行，已完整
// 读完，逐方法追过调用链）。关键证据汇总（详细出处见下方各方法注释）：
//
// 1. `class InputMessageView extends ConsumerStatefulWidget`（class id 2371），
//    `_InputMessageViewState extends ConsumerState<InputMessageView>`（class id 1871），
//    状态里有 `late FocusNode myFocusNode`。反汇编里这个 Widget 本身只有 1 个额外字段
//    （size 0x10，减去 Widget 基类开销后只够放 1 个引用），推断原始调用方传的是一个
//    "聊天上下文"对象（文件末尾还定义了一个独立的 `class ChatInfo extends Object`），
//    而不是分开的 chatId/chatType 两个参数。
//    **和任务约定签名的出入**：任务要求
//    `InputMessageView({Key? key, required this.chatId, required this.chatType})`，
//    `chatId` 为 `String`、`chatType` 为 `int`，和 `conversation_detail.dart` 调用方
//    约定一致；这是本任务的硬性约定（"构造参数...和 conversation_detail.dart 调用方
//    约定一致"），这里按约定实现为两个独立字段，不强行还原反汇编里"单个 ChatInfo 字段"
//    的布局。如果后续发现 `conversation_detail.dart` 真实传参方式不同，需要调整这里。
// 2. `build()`（约 1089 行起）依次调用 `buildTextField()` 和 `buildImageGridView()`；
//    `_showEmojiGridView()`（约 3188/5319 行）通过 `pages/my_home.dart` 里的一个
//    **静态** `isShowEmojiGridViewProvider` 字段控制表情面板显隐——这个字段属于
//    `my_home.dart`（不在本次允许修改的 3 个文件范围内，也没有被其它任务提供），所以
//    这里改成本 Widget 内部的 `bool _showEmojiPanel` 本地状态，效果等价（显隐一个表情
//    面板），具体全局共享那份状态的机制不还原。
//    `buildImageGridView()`（约 1715 行起）、`buildInstructionView()`（约 1748 行起，
//    机器人自定义指令菜单，对接 `NetDio().getInstructionList()`，见 962~1011 行调用
//    链）渲染"更多"面板；这里按任务描述简化为"图片 / 文件"两个入口，机器人指令菜单
//    （`CustomInputDialog` 的原始机器人表单用法）不在本文件职责范围内强行还原，用
//    TODO 注释标出。
// 3. **发送消息的真实调用链**（最关键的一条证据链，见 `_sendMessage`/其异步体
//    地址 0x7955a0 -> 0x7956fc 附近）：
//    - 通过 `context.read<MessageListNotifier>()`（`package:provider` 的
//      `ReadContext.read` 扩展）拿到 `MessageListNotifier`；
//    - 直接调用它的 `sendNewTextMessage(...)` 方法（`bl` 到
//      `package:myapp_mobile/provider/message_list_notifier.dart`），传入聊天上下文
//      字段、输入框文字等参数；
//    - **没有**在 `InputMessageView.dart` 里看到任何对 `NetDio().sendMessage(...)`
//      或 `WebsocketUtils().sendMessage(...)` 的直接调用——发送逻辑整个被委托给了
//      `MessageListNotifier`。
//    任务约定给出的 `MessageListNotifier` 签名里**只**保证了
//    `void addMessage(MessageItem item)`（用于乐观更新），没有 `sendNewTextMessage`
//    这个方法；而任务描述本身要求本文件"点击发送时...对接 WebsocketUtils.sendMessage
//    或 NetDio 对应方法二选一发送...发送后把消息加入 messageListProvider(chatId) 做
//    乐观更新，之后根据 WS/REST 返回结果更新状态"——这要求本文件自己做网络调用，而不是
//    像反汇编那样整个委托给 notifier。综合两方面证据，本文件的选择是：
//      **直接调用 `NetDio().sendMessage(MsgSendRequest)`（REST + protobuf，
//      `v1/msg/send-message`），不使用 WebsocketUtils。**
//    理由（证据 vs 推断，分开说明）：
//      - 证据：`lib/net/apis.dart` 里已经有明确实现、签名对应 proto 的
//        `Future<MsgSendResponse> sendMessage(MsgSendRequest request)`，命中
//        CONTRACT.md 第 2 节列出的 REST 路径 `v1/msg/send-message`。
//      - 证据：`lib/utils/websocket.dart`（`WebsocketUtils`）里 `sendMessage(cmd, data)`
//        是一个通用的 "cmd + data" 帧发送器，反汇编/当前实现里只看到它被用来发
//        `login`/`heartbeat` 两种帧，没有任何证据显示它被用来发送聊天消息本身。
//      - 推断：原始 APP 很可能是在 `MessageListNotifier.sendNewTextMessage` 内部再去
//        调用 `NetDio().sendMessage`（即 UI 层调用 notifier，notifier 内部再调用网络
//        层），但因为任务要求本文件自己对接网络层做乐观更新，这里把"调用 NetDio"这一步
//        从 notifier 提到了本文件里，notifier 只负责保存/展示 `MessageItem` 列表。
//    TODO(rebuild): 这是和反汇编"UI 只认 MessageListNotifier，网络调用全权交给它"
//    的架构不一致的地方，已经按任务描述的硬性要求调整，记录在案；如果后续
//    `message_list_notifier.dart` 自己也实现了等价的 `sendNewTextMessage`，两边可能
//    会重复发送同一条消息，需要和负责那个文件的子任务对齐一次。
// 4. `_onImageButtonPressed`（约 4565 行起的 `async_op`）：
//    `ImagePicker().pickImage(...)` -> 拿到 `XFile` -> `Qiniu.upload(file.path)` ->
//    `.then(...)` 回调（真正构造消息发送的逻辑在 `end_drawer.dart` 的一个匿名闭包里，
//    不在本文件职责范围）。本文件按同样的"选图 -> 上传七牛 -> 用返回的 key 构造
//    `Content.imageUrl` -> 发送"流程重建，发送这一步复用上面第 3 点的 `NetDio`
//    方案，不跳去 `end_drawer.dart` 抄代码。
// 5. `addEmoji`：表情面板点击表情时调用的是
//    `InputTextController.addEmoji`（反汇编第 7603 行附近确认的真实调用），本文件表情
//    面板里直接复用它。
// 6. `CustomInputDialog` 在本文件的唯一调用点是 `buildInstructionView` 里的机器人
//    自定义表单（见上方第 2 点），不是通用重命名场景；本文件不在"文字/图片/文件发送"
//    主流程里使用 `CustomInputDialog`，避免对一个没有反汇编证据支撑的"重命名入口"
//    编造调用，符合 CONTRACT 0.4 节"完全无法确定的业务细节不要编造成已确认行为"的要求。
//
// fengtwemoji 表情资源包缺失（CONTRACT.md 0.1 节）：表情面板用占位的 unicode emoji
// 文本按钮代替，整段用 `// TODO(rebuild): fengtwemoji 包缺失` 标注。
//
// === 1.0.12+13 新增（相对上一版反汇编 +1713 行，本次改动的主要内容）===
//
// 新反汇编目录：out/asm/myapp_mobile/pages/home/InputMessageView.dart（11701 行，
// 已完整读完、逐方法比对）。新增的具名方法有两个：`buildParentMsgView()` 和
// `counterView()`；`_InputMessageViewState` 的实例大小从 0x3c 涨到 0x44（新增 2 个
// String 字段，构造函数里都初始化成 `""`）。追完调用链后，结论是：这个版本新增/激活
// 了"引用回复"（quote reply）功能，证据如下：
//
// 1. `buildParentMsgView()`（新方法，在 `build()` 里最早被调用，地址 0x7eacb0）：
//    从 `context.read<MessageListNotifier>()` 读取一个字符串字段，若长度 > 0x16(22)
//    就截断成约 22 字符 + "..."，然后 `print()` 调试输出——但**不管走哪个分支，
//    最终都 `return Container(height: 0.0)`**，也就是说这个方法在当前版本里算出了
//    预览文本却从不把它渲染出来，视觉上完全不可见。看起来是这个功能早期的一次未完成
//    实现（或者是被后面 `counterView()` 取代但没删掉的遗留代码），本文件按证据如实
//    保留一个同样"算了但不显示"的占位方法，不放大解读成"这是真正生效的预览条"。
// 2. `counterView()`（新方法，在 `buildTextField()` 内被调用，地址 0x7e4294，名字
//    具有误导性——反编译出来的内容和"字数计数器"完全无关，是**真正生效的引用消息
//    预览条**）：
//    - 用 `ConsumerStatefulElement.watch` 监听 `pages/my_home.dart` 的一个 riverpod
//      `StateProvider<bool>`（`isShowParentMsgProvider`）；为 false 时整个方法只返回
//      一个普通 `Container()`（不占视觉重点，但不是零高度），为 true 时才构建真正的
//      预览条 UI。
//    - 预览条内容：从 `context.read<MessageListNotifier>()` 读一个字符串字段，
//      `replaceAll("\n", " ")` 把换行压成空格（避免多行消息把预览条撑高），用一个
//      左侧窄 `Container`（width: 20，纯装饰色条，类似"引用线"）+ `Text`（单行，
//      `TextOverflow.ellipsis`）+ 一个 `IconButton`（关闭按钮）组成一个 `Row`。
//    - 关闭按钮的 `onPressed`（地址 0x7e47d4 -> 0x7e4838，完整读过）在 `setState()`
//      里依次做了：
//      a) `context.read<MessageListNotifier>().clearParentId()`（**新方法**，
//         和同批次 `provider-rebuild` 子任务对接确认：`message_list_notifier.dart`
//         确实新增了 `setParentId(a, b)` / `clearParentId()`，已经接进
//         `sendText()`，证据链完全吻合）；
//      b) 把 `isShowInstructionProvider`、`isShowExtendViewProvider`、
//         `isShowEmojiGridViewProvider`、`isShowParentMsgProvider` 四个
//         riverpod bool `StateProvider` 全部设成 `false`——即"取消引用"的同时顺带
//         收起指令菜单/更多面板/表情面板。后三个 provider 属于 `my_home.dart`（不在
//         本文件允许修改的范围内，也不是这次任务新增的），本文件无法 1:1 复用它们，
//         改成清空本文件自己的 `_showEmojiPanel`/`_showMorePanel` 本地状态达到等价
//         效果（这两个本来就不是 riverpod provider，见上面第 2 条旧注释）。
// 3. `_sendMessage` 的 async 体（地址 0x7e3570）比旧版多了一段：发送成功后，
//    （地址 0x7e37bc 附近）无条件把 `isShowParentMsgProvider.state` 设回 `false`——
//    和 `message_list_notifier.dart` 里"发送成功后 `clearParentId()`"是同一个事件
//    点，两边配合把"引用中"状态收起。
// 4. 跨子任务交叉证据（来自 `net-rebuild`/`provider-rebuild` 两个子任务的提醒，均已
//    核实）：`MsgSendRequest`（proto 字段 8，`parent_id`）确实多了一次 setter 调用，
//    但真正落地的位置是 `message_list_notifier.dart::sendText()` 内部的
//    `content.parent = _replyToParentId`（`Content.parent`，不是
//    `MsgSendRequest.parentId`——两个字段都叫"引用/父消息 id"，容易搞混，这里以
//    `provider-rebuild` 实际读到的反汇编为准：是 `Content.parent`）。因为 `sendText`
//    已经处理了这一步，本文件不需要再自己设置一次。
//
// 本文件据此新增：
// - `ReplyToMessageEvent`（见下文顶层类）：消息列表页面（`chat_record.dart`/
//   `message_list/*`，均不在本次允许修改的 3 个文件范围内）长按某条消息选择"回复"
//   时，预期通过 `Global.eventBus.fire(ReplyToMessageEvent(...))` 通知本 Widget，
//   而不是本文件直接去改那些文件。这是本文件在"依赖的其它文件还没实现触发入口"情况下
//   按任务要求做的合理占位：事件类先定义好、本文件先把订阅/展示/清除这一半逻辑接完，
//   触发方（另一个子任务）接进来即可，不会卡住本任务。
// - `_replyTarget`（本地状态，`MessageItem?`）：承载被引用消息的完整内容（发送人、
//   文本），用于渲染预览条；同时调用 `MessageListNotifier.setParentId`/
//   `clearParentId()` 保持和 `sendText()` 读取的"正在引用的消息 id"同步。
//   TODO(rebuild): `setParentId(a, b)` 的第二个参数语义，`provider-rebuild` 自己
//   也没有确凿证据（可能和被@成员列表有关，但类型对不上）；本文件传入被引用消息的
//   发送者昵称作为最保守、最贴合"引用预览条通常需要展示的信息"的猜测，不代表已确认
//   的原始语义。
// - `_buildReplyPreviewBar()`（对应反汇编 `counterView()`，改了名字避免误导，
//   原始反汇编方法名在注释里保留以便核对）：真正渲染的引用预览条。
// - `buildParentMsgView()` 对应的"算了但不显示"占位没有必要单独重建成一个方法
//   （没有任何可观察的行为），直接在本文件头部注释说明即可，不新增死代码。

import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/models/message.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/home/input_text_controller.dart';
import 'package:myapp_mobile/proto/common/common.pb.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/message.pb.dart';
import 'package:myapp_mobile/provider/message_list_notifier.dart';
import 'package:myapp_mobile/utils/qiniu.dart';
import 'package:myapp_mobile/utils/utils.dart';

/// 通知 [InputMessageView] "用户想引用/回复这条消息" 的事件。
///
/// 对应 1.0.12+13 新增的"引用回复"功能（见文件头部第 4 节说明）。消息列表侧
/// （长按消息弹出菜单选择"回复"）目前不在本次允许修改的文件范围内，本文件先把
/// 事件类型和订阅/展示/清除逻辑定义好，作为合理占位：真正的触发点由负责消息列表
/// 的子任务通过 `Global.eventBus.fire(ReplyToMessageEvent(chatId: ..., message: ...))`
/// 接入，不需要再改动本文件。
class ReplyToMessageEvent {
  const ReplyToMessageEvent({required this.chatId, required this.message});

  /// 目标会话 ID；本 Widget 只在 `chatId == widget.chatId` 时响应，避免别的会话
  /// 的"回复"操作影响到当前输入框。
  final String chatId;

  /// 被引用的消息。
  final MessageItem message;
}

/// 聊天底部输入栏：文字输入 + 表情/更多面板切换 + 发送。
///
/// 构造参数与 `conversation_detail.dart` 调用方约定一致：[chatId] 是会话 ID
/// （字符串），[chatType] 是会话类型，类型为 proto `ChatType` 枚举（见
/// `lib/proto/common/common.pbenum.dart`）。
///
/// 注意（跨子任务对齐，2026-12-27）：原先按任务描述字面意思把 [chatType] 写成了
/// `int`；但 `message_list/message_list.dart` 的 `MessageListPage`、
/// `end_drawer.dart` 的 `EndDrawer`、`models/message.dart` 的 `MessageItem`
/// 都统一用 proto 的 `ChatType` 枚举（不是 int），`conversation_list.dart` 传给
/// `ConversationDetailPage` 的 `item.chatType` 本身也已经是 `ChatType`。为了避免
/// `conversation_detail.dart` 在 `MessageListPage`/`EndDrawer`/本 Widget 之间来回
/// 做 int<->enum 转换、互相类型对不上编译不过，这里改成和其它模块一致的
/// `ChatType` 类型。
class InputMessageView extends ConsumerStatefulWidget {
  const InputMessageView({
    Key? key,
    required this.chatId,
    required this.chatType,
  }) : super(key: key);

  final String chatId;
  final ChatType chatType;

  @override
  ConsumerState<InputMessageView> createState() => _InputMessageViewState();
}

class _InputMessageViewState extends ConsumerState<InputMessageView> {
  /// 对应反汇编里的 `late FocusNode myFocusNode`。
  final FocusNode myFocusNode = FocusNode();

  /// 输入框控制器：负责文字/@提及/表情块的管理（见 input_text_controller.dart）。
  final InputTextController _textController = InputTextController();

  final ImagePicker _imagePicker = ImagePicker();

  /// 表情面板显隐。
  ///
  /// 对应反汇编 `_showEmojiGridView` 控制的 `pages/my_home.dart::isShowEmojiGridViewProvider`
  /// 静态字段；该字段不在本任务允许修改的文件范围内，这里改成组件内部状态，效果等价。
  bool _showEmojiPanel = false;

  /// “更多”面板（图片/文件选择入口）显隐。
  bool _showMorePanel = false;

  /// 是否正在发送（上传媒体/等待接口返回），用于禁用发送按钮避免重复点击。
  bool _sending = false;

  /// 正在引用/回复的消息（1.0.12+13 新增，见文件头部第 4 节说明）。
  ///
  /// 非空时在输入框上方展示引用预览条（[_buildReplyPreviewBar]），并通过
  /// `MessageListNotifier.setParentId` 让 `sendText()` 发送时带上引用的消息 id；
  /// 发送成功或用户点关闭按钮都会清空。
  MessageItem? _replyTarget;

  StreamSubscription<ReplyToMessageEvent>? _replySub;

  @override
  void initState() {
    super.initState();
    // 输入框文字变化时刷新发送按钮的可点击状态。
    _textController.addListener(_onTextChanged);
    // 订阅"引用/回复某条消息"事件（见 ReplyToMessageEvent 的说明：触发方是消息列表
    // 页面，不在本次允许修改的文件范围内，这里先把接收端接完）。
    _replySub = Global.eventBus.on<ReplyToMessageEvent>().listen((event) {
      if (event.chatId != widget.chatId || !mounted) {
        return;
      }
      _startReply(event.message);
    });
  }

  void _onTextChanged() {
    setState(() {});
  }

  /// 开始引用/回复 [message]：记录本地预览状态，并同步给
  /// `MessageListNotifier.setParentId`，让 `sendText()` 发送时能带上引用的消息 id。
  ///
  /// 对应反汇编里"点击某条消息的引用/回复操作"这一触发路径（不在本文件范围内，见
  /// [ReplyToMessageEvent] 的说明）；本方法是触发之后、本文件自己负责的那一半。
  void _startReply(MessageItem message) {
    setState(() {
      _replyTarget = message;
    });
    // TODO(rebuild): setParentId 第二个参数语义不确定，见文件头部第 4 节说明，这里
    // 传入被引用消息的发送者昵称，是最保守的猜测，不代表已确认的原始语义。
    ref.read(messageListProvider.notifier).setParentId(
          message.msgId,
          message.senderNickname,
        );
  }

  /// 取消引用/回复：清空本地预览状态，并同步清空
  /// `MessageListNotifier` 里"正在引用"的状态。
  ///
  /// 对应反汇编里引用预览条关闭按钮的 `onPressed`（见文件头部第 2 节第 2 条的
  /// 完整调用链说明）。
  void _cancelReply() {
    if (_replyTarget == null) {
      return;
    }
    setState(() {
      _replyTarget = null;
      // 反汇编里关闭按钮同时收起了指令菜单/更多面板/表情面板（四个 riverpod
      // provider 一起置 false），本文件把其中"更多面板"/"表情面板"对应的本地状态
      // 也一并收起，效果等价；机器人指令菜单未在本文件还原，不存在对应状态可收。
      _showEmojiPanel = false;
      _showMorePanel = false;
    });
    ref.read(messageListProvider.notifier).clearParentId();
  }

  @override
  void dispose() {
    _replySub?.cancel();
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    myFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 对应反汇编 `build()`：依次放 buildTextField() 的那一行输入栏，以及按需展开的
    // 表情面板 / 更多面板（原文叫 buildImageGridView，这里拆成更直白的命名）。
    // 1.0.12+13 新增：引用预览条（对应反汇编 `counterView()`，见文件头部第 4 节），
    // 放在输入栏上方，`_replyTarget` 非空时才显示。
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Divider(height: 1),
          if (_replyTarget != null) _buildReplyPreviewBar(context),
          _buildInputBar(context),
          if (_showEmojiPanel) _buildEmojiPanel(context),
          if (_showMorePanel) _buildMorePanel(context),
        ],
      ),
    );
  }

  /// 引用消息预览条：左侧装饰色条 + 单行摘要（换行压成空格、超长省略） + 关闭按钮。
  ///
  /// 对应反汇编 `counterView()`（命名具有误导性，和字数计数无关；见文件头部第 4 节
  /// 完整调用链说明）。
  Widget _buildReplyPreviewBar(BuildContext context) {
    final MessageItem target = _replyTarget!;
    final String preview = target.content.text.replaceAll('\n', ' ');
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 3,
            height: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '回复 ${target.senderNickname}：$preview',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          IconButton(
            iconSize: 18,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.close),
            onPressed: _cancelReply,
          ),
        ],
      ),
    );
  }

  /// 底部输入栏：表情按钮 + 文字输入框（[InputTextController]）+ 更多按钮 + 发送按钮。
  ///
  /// 对应反汇编 `buildTextField()`（约 1089~1715 行区间内被调用）。
  Widget _buildInputBar(BuildContext context) {
    final bool canSend = _textController.text.trim().isNotEmpty && !_sending;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          IconButton(
            icon: Icon(
              _showEmojiPanel ? Icons.keyboard : Icons.emoji_emotions_outlined,
            ),
            onPressed: () {
              setState(() {
                _showEmojiPanel = !_showEmojiPanel;
                if (_showEmojiPanel) {
                  _showMorePanel = false;
                  myFocusNode.unfocus();
                } else {
                  myFocusNode.requestFocus();
                }
              });
            },
          ),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 120),
              child: TextField(
                controller: _textController,
                focusNode: myFocusNode,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  isCollapsed: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(18)),
                  ),
                  hintText: '发消息',
                ),
                onTap: () {
                  if (_showEmojiPanel || _showMorePanel) {
                    setState(() {
                      _showEmojiPanel = false;
                      _showMorePanel = false;
                    });
                  }
                },
                // 1.0.12+13 新增：iOS 上把输入法/外接键盘产出的 "\r" 统一替换成
                // "\n"（见 input_text_controller.dart 的 replaceNewLine()
                // 说明）；反汇编证据显示 Android 分支什么都不做，这里按
                // `Platform.isIOS` 原样保留这个平台判断。
                onChanged: (String value) {
                  if (Platform.isIOS) {
                    _textController.replaceNewLine();
                  }
                },
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () {
              setState(() {
                _showMorePanel = !_showMorePanel;
                if (_showMorePanel) {
                  _showEmojiPanel = false;
                  myFocusNode.unfocus();
                } else {
                  myFocusNode.requestFocus();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.send),
            color: canSend ? Theme.of(context).colorScheme.primary : Colors.grey,
            onPressed: canSend ? _sendTextMessage : null,
          ),
        ],
      ),
    );
  }

  /// 表情面板：fengtwemoji 包缺失（CONTRACT.md 0.1 节），用占位的 unicode emoji
  /// 按钮代替真正的云湖自定义表情资源。
  // TODO(rebuild): fengtwemoji 包缺失，这里只是占位 Widget。
  Widget _buildEmojiPanel(BuildContext context) {
    const List<String> placeholderEmojis = <String>[
      '😀', '😁', '😂', '🤣', '😊', '😍', '😘', '😜',
      '🤔', '😎', '😭', '😡', '👍', '👏', '🙏', '🎉',
    ];
    return SizedBox(
      height: 220,
      child: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8,
        ),
        itemCount: placeholderEmojis.length,
        itemBuilder: (BuildContext context, int index) {
          final String emoji = placeholderEmojis[index];
          // 对应反汇编里表情面板点击表情调用的
          // `InputTextController.addEmoji`（约 7603 行附近确认的真实调用）。
          return InkWell(
            onTap: () => _textController.addEmoji(emoji),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
          );
        },
      ),
    );
  }

  /// “更多”面板：图片 / 文件选择入口。
  ///
  /// 对应反汇编 `buildImageGridView()` / `buildInstructionView()` 所在的"更多"区域；
  /// 机器人自定义指令菜单（`buildInstructionView` 里对接 `NetDio().getInstructionList()`
  /// 和 `CustomInputDialog` 的机器人表单）超出本次任务"文字/图片/文件发送"的范围，
  /// 不在这里还原。
  // TODO(rebuild): 机器人自定义指令菜单（buildInstructionView）未还原，仅保留
  // 图片 / 文件两个入口。
  Widget _buildMorePanel(BuildContext context) {
    return SizedBox(
      height: 120,
      child: GridView.count(
        padding: const EdgeInsets.all(12),
        crossAxisCount: 4,
        children: <Widget>[
          _buildMorePanelItem(
            icon: Icons.image_outlined,
            label: '图片',
            onTap: _onImageButtonPressed,
          ),
          _buildMorePanelItem(
            icon: Icons.insert_drive_file_outlined,
            label: '文件',
            onTap: _onFileButtonPressed,
          ),
        ],
      ),
    );
  }

  Widget _buildMorePanelItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 28),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // 发送：文字消息
  // ---------------------------------------------------------------------

  /// 发送一条文本消息。
  ///
  /// 跨子任务对齐（2026-12-27）：真实落地的 `MessageListNotifier` 已经自带
  /// `sendText(String text)`（内部完成乐观插入 + 调 `NetDio().sendMessage()` +
  /// 回填发送状态 + 发送成功后 `clearParentId()`，见
  /// `provider/message_list_notifier.dart`），不需要也不应该本文件再自己拼一遍
  /// `MsgSendRequest`/自己维护乐观消息——否则两边都发一次，服务端会收到重复消息。
  ///
  /// 但 `sendText` 内部构造的 `Content` 只有纯文本，不带 `at`（@提及）字段；
  /// 本文件的 [InputTextController] 支持 @提及，所以分两种情况：
  /// - 没有 @提及：直接走 `sendText`，复用它的乐观更新/状态回填/引用回复逻辑
  ///   （发送前已经通过 [_startReply] 调用过 `setParentId`，`sendText` 内部会
  ///   读取并在发送成功后自动清空，本文件只需要把本地预览条状态 [_replyTarget]
  ///   也一并清掉）。
  /// - 有 @提及：`sendText` 无法表达这种富内容，退化为 [_sendRichContent]
  ///   （本文件自己调 `NetDio().sendMessage`，成功/失败后刷新一次历史），
  ///   // TODO(rebuild): 如果后续 `MessageListNotifier` 补充一个支持传入
  ///   // 完整 `Content` 的发送方法（例如 `sendContent(Content, ContentType)`），
  ///   // 这里应该改回统一调用它，拿到和纯文本一样的即时乐观更新体验。
  Future<void> _sendTextMessage() async {
    final String text = _textController.text.trim();
    if (text.isEmpty || _sending) {
      return;
    }
    final List<String> mentionedUserIds = _textController.mentionedUserIds;
    if (mentionedUserIds.isEmpty) {
      setState(() => _sending = true);
      try {
        await ref.read(messageListProvider.notifier).sendText(text);
      } finally {
        if (mounted) {
          setState(() {
            _sending = false;
            // `sendText` 内部已经 `clearParentId()`，这里把本地预览条状态同步
            // 清空（见文件头部第 4 节：两边配合收起"引用中"状态）。
            _replyTarget = null;
          });
        } else {
          _sending = false;
          _replyTarget = null;
        }
      }
    } else {
      final Content content = Content()
        ..text = text
        ..at.addAll(mentionedUserIds);
      // 1.0.12+13 新增：这条分支本质上还是发文本消息，只是因为带 @提及走不了
      // `sendText`，这里按同样的证据（`Content.parent` 承载引用的消息 id）补上，
      // 避免"带 @提及的引用回复"丢失引用关系。
      final MessageItem? replyTarget = _replyTarget;
      if (replyTarget != null) {
        content.parent = replyTarget.msgId;
      }
      await _sendRichContent(content, ContentType.CONTENT_TYPE_TEXT);
      if (replyTarget != null) {
        _cancelReply();
      }
    }
    _textController.clearAll();
  }

  /// 发送文本以外的富内容消息（图片/文件，以及带 @提及的文本）。
  ///
  /// 跨子任务对齐（2026-12-27）：`MessageListNotifier` 目前只公开了
  /// `sendText(String)`，没有一个能传入任意 `Content`/`ContentType` 的通用发送
  /// 方法，也没有公开的"把一条消息加入当前列表"的方法（`_appendLocal` 是私有
  /// 的），本文件没法像最初设想的那样自己做乐观插入。这里改为：直接调
  /// `NetDio().sendMessage(MsgSendRequest)`，发送完成后（无论成功失败）调用
  /// `MessageListNotifier.loadHistory()` 重新拉取当前会话的消息列表，让新消息
  /// 通过服务端最新数据自然出现。
  /// TODO(rebuild): 相比纯文本 `sendText` 的即时乐观更新，这里会有一次网络
  /// 往返的延迟才能在列表里看到刚发的图片/文件消息，且发送失败时不会展示本地
  /// 的"失败"气泡（只是不会出现在刷新后的列表里）；如果以后
  /// `MessageListNotifier` 补充通用发送方法，应改回统一调用它。
  Future<void> _sendRichContent(Content content, ContentType contentType) async {
    setState(() => _sending = true);
    try {
      final MsgSendRequest request = MsgSendRequest()
        ..msgId = Utils.getUUID()
        ..chatId = widget.chatId
        ..chatType = widget.chatType
        ..content = content
        ..contentType = contentType;
      await NetDio().sendMessage(request);
    } catch (_) {
      // TODO(rebuild): 反汇编里没有看到失败时的具体重试/提示逻辑，这里只是
      // 不往下走刷新，不编造失败提示的具体文案/交互。
      return;
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      } else {
        _sending = false;
      }
    }
    await ref.read(messageListProvider.notifier).loadHistory();
  }

  // ---------------------------------------------------------------------
  // 发送：图片消息
  // ---------------------------------------------------------------------

  /// 对应反汇编 `_onImageButtonPressed`（约 4565 行 `async_op`）：
  /// `ImagePicker().pickImage(...)` -> `Qiniu.upload(file.path)` -> 用上传返回的 key
  /// 构造图片消息发送。
  Future<void> _onImageButtonPressed() async {
    setState(() => _showMorePanel = false);
    final XFile? picked = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (picked == null) {
      return;
    }
    setState(() => _sending = true);
    try {
      final String? imageKey = await Qiniu.upload(picked.path);
      if (imageKey == null) {
        // TODO(rebuild): 反汇编 `Qiniu.upload` 本身没有看到上传失败时的具体 UI 提示，
        // 这里直接放弃这次发送，不编造失败提示的具体文案/交互。
        return;
      }
      final File file = File(picked.path);
      final int fileSize = await file.length();
      final Content content = Content()
        ..imageUrl = imageKey
        ..imageName = picked.name;
      // TODO(rebuild): 图片宽高在反汇编 `MediaInfo`/`Content` 的实际赋值点未能确认
      // 具体由谁（上传返回值还是本地解码）提供，这里暂不填充 imageWidth/imageHeight，
      // 只记录文件大小用于后续可能的展示。
      content.fileSize = fixnumInt64(fileSize);
      await _sendRichContent(content, ContentType.CONTENT_TYPE_IMAGE);
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      } else {
        _sending = false;
      }
    }
  }

  // ---------------------------------------------------------------------
  // 发送：文件消息
  // ---------------------------------------------------------------------

  /// “文件”入口：反汇编里没有找到直接证据（`file_picker` 在本文件反汇编文本里没有
  /// 出现过），按任务描述"更多面板里的图片/文件选择用 image_picker/file_picker"的
  /// 明确要求，和图片发送走同样的"选择 -> 七牛上传 -> 构造 Content -> 发送"流程。
  // TODO(rebuild): 本方法整体没有反汇编依据，是按任务描述要求、参照图片发送流程做的
  // 最小可用实现。
  Future<void> _onFileButtonPressed() async {
    setState(() => _showMorePanel = false);
    final FilePickerResult? result = await FilePicker.platform.pickFiles();
    final String? path = result?.files.single.path;
    if (path == null) {
      return;
    }
    setState(() => _sending = true);
    try {
      final String? fileKey = await Qiniu.upload(path);
      if (fileKey == null) {
        return;
      }
      final File file = File(path);
      final int fileSize = await file.length();
      final Content content = Content()
        ..fileUrl = fileKey
        ..fileName = result!.files.single.name;
      content.fileSize = fixnumInt64(fileSize);
      await _sendRichContent(content, ContentType.CONTENT_TYPE_FILE);
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      } else {
        _sending = false;
      }
    }
  }
}

/// `Content.fileSize`/`videoDuration` 等字段是 proto `int64`（Dart 里是
/// `package:fixnum` 的 `Int64`），这里用一个小工具函数把普通 `int` 转过去，避免每处
/// 都重复 import 细节。
Int64 fixnumInt64(int value) => Int64(value);
