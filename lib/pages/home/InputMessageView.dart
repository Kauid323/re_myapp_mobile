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

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/home/input_text_controller.dart';
import 'package:myapp_mobile/proto/common/common.pb.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/message.pb.dart';
import 'package:myapp_mobile/provider/message_list_notifier.dart';
import 'package:myapp_mobile/utils/qiniu.dart';
import 'package:myapp_mobile/utils/utils.dart';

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

  @override
  void initState() {
    super.initState();
    // 输入框文字变化时刷新发送按钮的可点击状态。
    _textController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    myFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 对应反汇编 `build()`：依次放 buildTextField() 的那一行输入栏，以及按需展开的
    // 表情面板 / 更多面板（原文叫 buildImageGridView，这里拆成更直白的命名）。
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Divider(height: 1),
          _buildInputBar(context),
          if (_showEmojiPanel) _buildEmojiPanel(context),
          if (_showMorePanel) _buildMorePanel(context),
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
  /// 回填发送状态，见 `provider/message_list_notifier.dart`），不需要也不应该
  /// 本文件再自己拼一遍 `MsgSendRequest`/自己维护乐观消息——否则两边都发一次，
  /// 服务端会收到重复消息。
  ///
  /// 但 `sendText` 内部构造的 `Content` 只有纯文本，不带 `at`（@提及）字段；
  /// 本文件的 [InputTextController] 支持 @提及，所以分两种情况：
  /// - 没有 @提及：直接走 `sendText`，复用它的乐观更新/状态回填。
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
          setState(() => _sending = false);
        } else {
          _sending = false;
        }
      }
    } else {
      final Content content = Content()
        ..text = text
        ..at.addAll(mentionedUserIds);
      await _sendRichContent(content, ContentType.CONTENT_TYPE_TEXT);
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
