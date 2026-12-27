import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:myapp_mobile/models/message.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/provider/message_list_notifier.dart';

/// 长按消息弹出的操作菜单。
///
/// 对应反汇编 `pages/home/message_list/popup_menu.dart` 里的
/// `WPopupMenu` / `_WPopupMenuState` / `MenuPopWidget`
/// （class id 2346 / 1846 / 2345）。
///
/// **反汇编证据**：
/// - `_WPopupMenuState.onLongPress()` 通过 `OverlayEntry` 弹出一个
///   `MenuPopWidget`，内部是 `Material` + `Row` 排列的若干图标按钮，能看到
///   资源名 `images/right_gray.png` / `images/right_white.png`
///   （横向滚动指示箭头之类的小图标)，以及大量 `Instance_MaterialColor` /
///   `Instance_BoxShape` / `Instance_Clip` 这类纯样式字面量；但具体每一项
///   菜单文案（"复制"/"撤回"/...)的字符串常量没有落在这几段反汇编截取
///   范围内，只能确认"这是一个长按后弹出的、横向排列图标的操作条"这个
///   UI 形态，没法确认逐项文案和图标资源。
/// - `w_popup_menu` 是 `pubspec.yaml` 里已经声明的第三方包，原始实现大概率
///   是基于这个包的 `WPopupMenu` 封装的，但其内部实现（如何定位、如何做
///   浮层动画）在这个反汇编文件里主要是纯布局信息，没有调用链证据能确认
///   具体被包装成什么样子。
///
/// **本文件采用的重建方式**：按任务描述里列出的菜单项（复制/撤回/引用/
/// 转发/删除）做了一个用标准 `showModalBottomSheet` 实现的操作菜单，不依赖
/// `w_popup_menu` 包的具体 API（避免因为不确定该包真实签名导致编译不过），
/// 具体图标/样式都是最小可用实现，不代表已确认的原始视觉效果。
///
/// **2026-12-27 云湖 1.0.12+13 新版本更新（新反汇编
/// `out/asm/.../message_list.dart`，比旧版本 +581 行）**：
/// - 新增了确凿的字符串证据：长按菜单的 `onLongPress` 结果分发闭包里新增了
///   一支按菜单项文本 `"引用"` 匹配的分支（紧挨着已有的 `"复制全部"`/
///   `"撤回"` 分支，同一个 switch 结构），说明这个版本的长按菜单新增了
///   "引用"菜单项。这个分支的证据链很完整：
///   1. 按 `item.contentType` switch 出一段"引用预览文本"：
///      `ContentType.CONTENT_TYPE_TEXT` -> `"$senderNickname:$text"`
///      （反汇编里是 `(昵称) + ":" + Content.text` 两次字符串 `+`，
///      具体昵称是从哪个对象上取的在当前读取范围内无法 100% 确认是不是
///      `Sender.senderNickname`，但语义上最贴合——这里按这个推断实现）；
///      `CONTENT_TYPE_IMAGE` -> `"图片消息"`；`CONTENT_TYPE_MARKDOWN` ->
///      `"MARKDOWN消息"`；`CONTENT_TYPE_FILE` -> `"文件消息"`；
///      `CONTENT_TYPE_FORM` -> `"表单消息"`；其它类型 -> `""`（和旧版本
///      一样，这个 switch 到 FORM 为止没有 VIDEO/AUDIO 等分支）。
///   2. 算出预览文本后，调用
///      `context.read<MessageListNotifier>().setParentId(item.msgId, 预览文本)`。
/// - 这两点和已经落地的 `lib/provider/message_list_notifier.dart`
///   （该文件自己的改动记录里也写了同一个新版本的 `setParentId(a, b)` 新增
///   方法）完全对得上：`a` = 被引用消息的 `msgId`，`b` = 上面这段按
///   `ContentType` 生成的预览文本——**这解了那个文件里关于第二个参数
///   （`replyToExtra`）具体语义"没有确凿证据"的疑问**：它就是"引用预览文本"，
///   不是别的东西。已经在任务汇报里把这个发现同步给负责那个文件的子任务。
/// - 原始实现里这个 switch-分发逻辑是写在 `message_list.dart` 的
///   `renderItemRegular` 内部闭包里的（和 `"撤回"` 分支同一个函数），不是在
///   `popup_menu.dart`（原始 `popup_menu.dart` 这个版本只有 `WPopupMenu`/
///   `MenuPopWidget` 的类声明顺序变了，没有新增业务字符串，已单独核对过）。
///   本工程的架构选择是把"长按菜单各选项按钮文案 + 点击后的业务动作"都收敛
///   在这个 `PopupMenu` 里（而不是像原始实现那样散落在
///   `message_list.dart` 的匿名闭包里），所以这个新证据被还原到了这个文件，
///   而不是 `message_list.dart`——这是和原始文件边界不一致的地方，之前的
///   "撤回"逻辑落地时已经是这个架构选择，这次保持一致。
class PopupMenu extends StatelessWidget {
  const PopupMenu({
    Key? key,
    required this.item,
    required this.isSelf,
    this.onReply,
    this.onForward,
  }) : super(key: key);

  final MessageItem item;

  /// 是否为自己发送的消息；只有自己发送、且在限时内的消息才允许撤回，
  /// 也只有自己发送的消息才展示"删除"。
  final bool isSelf;

  final void Function(MessageItem item)? onReply;
  final void Function(MessageItem item)? onForward;

  /// 消息允许撤回的时限（毫秒）。
  ///
  /// TODO(rebuild): 本次读取的 popup_menu.dart 反汇编截取范围里没有看到
  /// 撤回时限判断的具体字面量，这里参考常见同类 IM 产品的 2 分钟限制做
  /// 一个最小可用实现，不代表已确认的原始行为；如果以后在别的反汇编文件
  /// 里看到真实的时限常量，需要同步改过来。
  static const int recallTimeLimitMs = 2 * 60 * 1000;

  static bool canRecall(MessageItem item, bool isSelf) {
    if (!isSelf || item.isRecall) {
      return false;
    }
    final int elapsed = DateTime.now().millisecondsSinceEpoch - item.sendTime;
    return elapsed >= 0 && elapsed <= recallTimeLimitMs;
  }

  /// 弹出长按菜单。
  ///
  /// [position] 目前只保留给未来扩展（比如定位浮层出现的位置），当前实现
  /// 统一用 `showModalBottomSheet` 展示，不依赖具体坐标；保留这个参数是
  /// 为了匹配调用方（`MessageUnit`）约定的签名。
  static Future<void> show(
    BuildContext context,
    Offset position, {
    required MessageItem item,
    required bool isSelf,
    void Function(MessageItem item)? onReply,
    void Function(MessageItem item)? onForward,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return PopupMenu(
          item: item,
          isSelf: isSelf,
          onReply: onReply,
          onForward: onForward,
        );
      },
    );
  }

  Future<void> _copy(BuildContext context) async {
    // BuildContext.mounted 是 Flutter 3.7+ 才有的 API，这里锁定的是 3.0.x，
    // 改成在 await 之前先拿到 NavigatorState，避免 await 之后再用 context。
    final NavigatorState navigator = Navigator.of(context);
    await Clipboard.setData(ClipboardData(text: item.content.text));
    navigator.pop();
  }

  Future<void> _recall(BuildContext context, WidgetRef ref) async {
    Navigator.of(context).pop();
    try {
      await NetDio.instance.reacllMsgList(
        msgId: <String>[item.msgId],
        chatId: item.chatId,
        chatType: item.chatType,
      );
      // 跨子任务对齐（2026-12-27）：真实落地的 `MessageListNotifier` 没有
      // `recall(msgId)` 这个方法（它暴露的是 `openChat`/`loadHistory`/
      // `loadMoreHistory`/`sendText`），这里撤回成功后改为重新拉取一次当前
      // 会话的历史（`loadHistory`），让撤回状态（`isRecall`）通过服务端最新
      // 数据自然刷新，而不是在本地直接改某条消息的字段。
      // TODO(rebuild): 这样撤回后会有一次网络往返的短暂延迟才能看到"已撤回"
      // 提示，不是纯本地乐观更新；如果后续 `MessageListNotifier` 补充了按
      // msgId 更新本地状态的方法，这里可以改回即时本地更新。
      await ref.read(messageListProvider.notifier).loadHistory();
    } catch (_) {
      // TODO(rebuild): 反汇编未截获撤回失败的提示文案，这里先吞掉异常；
      // 实际工程里应该用 BotToast 等组件提示用户撤回失败、恢复 UI 状态。
    }
  }

  /// 按 [ContentType] 生成"引用预览文本"。
  ///
  /// 对应反汇编证据见类注释 2026-12-27 条目：TEXT 用 `"昵称:正文"`，
  /// IMAGE/MARKDOWN/FILE/FORM 用固定占位文案，其它类型没有对应分支、
  /// 退化成空字符串（和反汇编里这个 switch 的覆盖范围完全一致，没有凭空
  /// 扩展到 VIDEO/AUDIO 等反汇编没出现过的分支）。
  static String _buildQuotePreviewText(MessageItem item) {
    switch (item.contentType) {
      case ContentType.CONTENT_TYPE_TEXT:
        // TODO(rebuild): 反汇编能确认是"某个昵称" + ":" + `Content.text`
        // 两次字符串拼接，但具体昵称取自哪个对象在当前读取范围内无法
        // 100% 确认是 `item.senderNickname`（最贴合语义的推断），不排除
        // 实际取的是别的字段。
        return '${item.senderNickname}:${item.content.text}';
      case ContentType.CONTENT_TYPE_IMAGE:
        return '图片消息';
      case ContentType.CONTENT_TYPE_MARKDOWN:
        return 'MARKDOWN消息';
      case ContentType.CONTENT_TYPE_FILE:
        return '文件消息';
      case ContentType.CONTENT_TYPE_FORM:
        return '表单消息';
      default:
        return '';
    }
  }

  /// "引用"操作：记录被引用消息的 id + 预览文本到
  /// `MessageListNotifier.setParentId`，下一条发送的消息会把
  /// `被引用消息 id` 带进 `Content.parent`（真实逻辑见
  /// `message_list_notifier.dart::sendText`）。
  ///
  /// 对应反汇编证据见类注释 2026-12-27 条目。
  void _quote(BuildContext context, WidgetRef ref) {
    Navigator.of(context).pop();
    final String previewText = _buildQuotePreviewText(item);
    ref.read(messageListProvider.notifier).setParentId(item.msgId, previewText);
    // 反汇编里这一步之后原始实现还顺手把首页"教学提示"面板的显示状态设成
    // false（`isShowInstructionProvider` 的 `StateController<bool>`），
    // 这个状态属于 `pages/my_home.dart`，不在本次允许修改的 4 个文件范围内，
    // 这里不处理；[onReply] 回调留给调用方（`MessageListPage`）做"引用后
    // 聚焦输入框"之类的后续 UI 动作，不是反汇编逐字节还原，是合理的交互补全。
    onReply?.call(item);
  }

  @override
  Widget build(BuildContext context) {
    final bool allowRecall = canRecall(item, isSelf);
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, _) {
        return SafeArea(
          child: Material(
            color: Colors.white,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(12)),
            child: Wrap(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.copy),
                  title: const Text('复制'),
                  onTap: () => _copy(context),
                ),
                ListTile(
                  leading: const Icon(Icons.format_quote),
                  title: const Text('引用'),
                  onTap: () => _quote(context, ref),
                ),
                ListTile(
                  leading: const Icon(Icons.forward),
                  title: const Text('转发'),
                  onTap: () {
                    Navigator.of(context).pop();
                    onForward?.call(item);
                  },
                ),
                if (allowRecall)
                  ListTile(
                    leading: const Icon(Icons.undo),
                    title: const Text('撤回'),
                    onTap: () => _recall(context, ref),
                  ),
                if (isSelf)
                  ListTile(
                    leading: const Icon(Icons.delete, color: Colors.red),
                    title: const Text(
                      '删除',
                      style: TextStyle(color: Colors.red),
                    ),
                    onTap: () {
                      // TODO(rebuild): 反汇编未截获"删除"对应的具体业务逻辑
                      // （是仅本地删除还是也调用服务端接口），且
                      // MessageListNotifier 当前约定签名只明确了
                      // loadMore()/recall() 两个方法，这里不调用未经约定的
                      // 方法，只关闭菜单，避免引入编译期找不到符号的问题。
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
