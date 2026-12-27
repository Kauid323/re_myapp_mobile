import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:myapp_mobile/models/message.dart';
import 'package:myapp_mobile/net/apis.dart';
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
/// **本文件采用的重建方式**：按任务描述里列出的菜单项（复制/撤回/引用
/// （这里用"回复"）/转发/删除）做了一个用标准 `showModalBottomSheet`
/// 实现的操作菜单，不依赖 `w_popup_menu` 包的具体 API（避免因为不确定
/// 该包真实签名导致编译不过），具体图标/文案/样式都是最小可用实现，不代表
/// 已确认的原始视觉效果。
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
                  leading: const Icon(Icons.reply),
                  title: const Text('回复'),
                  onTap: () {
                    Navigator.of(context).pop();
                    onReply?.call(item);
                  },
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
