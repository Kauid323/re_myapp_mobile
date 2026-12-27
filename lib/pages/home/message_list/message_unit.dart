import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:myapp_mobile/common/constants_colors.dart';
import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/component/photo_preview.dart';
import 'package:myapp_mobile/models/message.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';

import 'popup_menu.dart';
import 'triangle_painter.dart';

/// 单条消息气泡。
///
/// 对应反汇编 `pages/home/message_list/message_unit.dart` 中的
/// `MessageUnitPage` / `_MessageUnitPageState`
/// （class id 2369 / 1869）。
///
/// **反汇编证据（ContentType 分支，最关键的还原点）**：
/// `_MessageUnitPageState.build()` 里能清楚看到一串按
/// `item.content_type`（寄存器里是 `Content.contentType` 取出来的枚举值）
/// 做相等比较、逐一跳转到专门的 `_buildXxxMessage()` 方法的调用链，
/// 按反汇编里出现的先后顺序是：
///   1. `ContentType.CONTENT_TYPE_TEXT`  -> `_buildTextMessage(...)`
///   2. `ContentType.CONTENT_TYPE_IMAGE` -> `_buildImageMessage(...)`
///      （调用方传入了 `Sender.senderNickname()` 和图片相关字段）
///   3. `ContentType.CONTENT_TYPE_MARKDOWN` -> `_buildMarkdownMessage(...)`
///   4. `ContentType.CONTENT_TYPE_FILE` -> `_buildFileMessage(...)`
///      （调用方传入了 `User1.avatarUrl()` 和 `Content.fileUrl()`）
///   5. 再往下一支走到 `Content.formJson()`，说明还有一个表单消息分支
///      （对应 `ContentType.CONTENT_TYPE_FORM`）。
/// 这段反汇编还能看到字符串常量 `"未填写"` / `"未选择"` / `"是"` / `"否"`，
/// 符合"表单消息"渲染动态表单字段时常见的占位文案。
/// 另外在别处能看到 `Instance_FengTwemojiFormat`，对应 CONTRACT.md 0.5 节
/// 提到的表情面板（`fengtwemoji` 包缺失，这里不渲染表情面板本体）。
/// 视频/语音（`CONTENT_TYPE_VIDEO`/`CONTENT_TYPE_AUDIO`）等其它分支没有
/// 落在本次读取的反汇编截取范围内（文件总长超过 4000 行反汇编文本，只
/// 读取到了 `ContentType` 分发链路这一段），下面按 proto `Content` 消息里
/// 对应的字段（`videoUrl`/`videoDuration`、`audioUrl`/`audioDuration`）
/// 做了合理推断补全，并用 TODO 注释标出。
///
/// **推断（非反汇编直接证据）**：
/// - 左右对齐、气泡颜色：反汇编本身没有在这几段截取里出现
///   `Global.userInfo` 的直接比较指令，但 `MsgListResponseMsgItem` 带有
///   `position`（"left"/"right"）字段，且 CONTRACT.md 第 4 节明确要求用
///   `Global.userInfo` 判断是否自己发送——这里采用"按 `item.senderId` 是否
///   等于 `Global.userInfo.userId` 判断"的实现，比直接相信服务端下发的
///   `position` 字段更贴合"客户端自己判断左右对齐"的需求（服务端的
///   `position` 更像是给旧版不做本地判断的客户端用的兜底值）。
/// - 三角尖角、长按菜单、图片预览：按 CONTRACT.md 对
///   `TrianglePainter`/`PopupMenu`/`PhotoPreviewPage` 的约定签名接入，
///   具体触发时机（长按弹菜单、点击图片查看大图）是本任务描述明确要求的
///   交互，不是反汇编逐字节还原。
class MessageUnit extends StatelessWidget {
  const MessageUnit({
    Key? key,
    required this.item,
    this.onLongPress,
    this.onResend,
    this.onReply,
    this.onForward,
  }) : super(key: key);

  /// 要渲染的消息。
  final MessageItem item;

  /// 长按消息的回调；不传时默认弹出 [PopupMenu]。
  final void Function(MessageItem item)? onLongPress;

  /// 点击“发送失败”状态图标时的重发回调。
  final void Function(MessageItem item)? onResend;

  final void Function(MessageItem item)? onReply;
  final void Function(MessageItem item)? onForward;

  bool get _isSelf =>
      item.senderId.isNotEmpty && item.senderId == Global.userInfo.userId;

  @override
  Widget build(BuildContext context) {
    final bool isSelf = _isSelf;
    final Color bubbleColor =
        isSelf ? ChatColors.primaryColorValue : const Color(0xFFF0F0F0);
    final Color textColor = isSelf ? Colors.white : Colors.black87;

    final Widget avatar = CircleAvatar(
      radius: 18,
      backgroundColor: Colors.grey.shade200,
      backgroundImage: item.senderAvatarUrl.isEmpty
          ? null
          : CachedNetworkImageProvider(
              item.senderAvatarUrl,
              headers: const <String, String>{
                'Referer': 'http://myapp.jwznb.com',
              },
            ),
      child: item.senderAvatarUrl.isEmpty
          ? const Icon(Icons.person, size: 18, color: Colors.grey)
          : null,
    );

    final Widget bubble = GestureDetector(
      onLongPress: () {
        if (onLongPress != null) {
          onLongPress!(item);
        } else {
          PopupMenu.show(
            context,
            Offset.zero,
            item: item,
            isSelf: isSelf,
            onReply: onReply,
            onForward: onForward,
          );
        }
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            constraints: const BoxConstraints(maxWidth: 240),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: _buildContent(context, textColor),
          ),
          Positioned(
            top: 12,
            left: isSelf ? null : -6,
            right: isSelf ? -6 : null,
            child: SizedBox(
              width: 6,
              height: 12,
              child: CustomPaint(
                painter:
                    TrianglePainter(color: bubbleColor, isInverted: isSelf),
              ),
            ),
          ),
        ],
      ),
    );

    final List<Widget> rowChildren = isSelf
        ? <Widget>[
            _buildStatus(),
            const SizedBox(width: 6),
            Flexible(child: bubble),
            const SizedBox(width: 8),
            avatar,
          ]
        : <Widget>[
            avatar,
            const SizedBox(width: 8),
            Flexible(child: bubble),
          ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        crossAxisAlignment:
            isSelf ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: <Widget>[
          if (!isSelf && item.senderNickname.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 46, bottom: 2),
              child: Text(
                item.senderNickname,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          Row(
            mainAxisAlignment:
                isSelf ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: rowChildren,
          ),
        ],
      ),
    );
  }

  /// 发送状态指示：发送中转圈 / 失败感叹号（点击重发）/ 成功不显示。
  Widget _buildStatus() {
    switch (item.sendStatus) {
      case MessageSendStatus.sending:
        return const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case MessageSendStatus.failed:
        return GestureDetector(
          onTap: () => onResend?.call(item),
          child: const Icon(Icons.error, color: Colors.red, size: 20),
        );
      case MessageSendStatus.success:
        return const SizedBox(width: 16, height: 16);
    }
  }

  /// 按 [ContentType] 分支渲染不同类型的消息内容。
  ///
  /// 分支顺序和实现依据见类注释：TEXT / IMAGE / MARKDOWN / FILE / FORM 有
  /// 反汇编里明确的 `_buildXxxMessage()` 调用链证据；VIDEO / AUDIO /
  /// 其余类型是基于 proto `Content` 字段做的合理推断（打了 TODO）。
  Widget _buildContent(BuildContext context, Color textColor) {
    switch (item.contentType) {
      case ContentType.CONTENT_TYPE_TEXT:
        return Text(
          item.content.text,
          style: TextStyle(color: textColor, fontSize: 15),
        );

      case ContentType.CONTENT_TYPE_IMAGE:
        final String imageUrl = item.content.imageUrl;
        return GestureDetector(
          onTap: imageUrl.isEmpty
              ? null
              : () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PhotoPreviewPage(
                        imageUrls: <String>[imageUrl],
                      ),
                    ),
                  );
                },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: imageUrl.isEmpty
                ? const SizedBox(
                    width: 160,
                    height: 120,
                    child: Icon(Icons.image_not_supported),
                  )
                : CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: 160,
                    fit: BoxFit.cover,
                    httpHeaders: const <String, String>{
                      'Referer': 'http://myapp.jwznb.com',
                    },
                    placeholder: (_, __) => const SizedBox(
                      width: 160,
                      height: 120,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (_, __, ___) => const SizedBox(
                      width: 160,
                      height: 120,
                      child: Icon(Icons.broken_image),
                    ),
                  ),
          ),
        );

      case ContentType.CONTENT_TYPE_MARKDOWN:
        // TODO(rebuild): 原工程依赖 flutter_highlighter/highlighter 做代码
        // 块高亮渲染（pubspec 已声明依赖），这里反汇编只截获了跳转到
        // `_buildMarkdownMessage()` 的调用点，方法体本身不在读取范围内，
        // 先用纯文本展示 markdown 源文本做最小可用实现。
        return Text(
          item.content.text,
          style: TextStyle(color: textColor, fontSize: 15),
        );

      case ContentType.CONTENT_TYPE_FILE:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.insert_drive_file, color: textColor),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                item.content.fileName.isEmpty
                    ? '[文件]'
                    : item.content.fileName,
                style: TextStyle(color: textColor),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );

      case ContentType.CONTENT_TYPE_FORM:
        // TODO(rebuild): 反汇编能确认表单消息走 `Content.formJson` 分支
        // （字符串常量 "未填写"/"未选择"/"是"/"否" 证明原始实现会解析
        // formJson 并渲染成动态表单项），但方法体不在读取范围内，无法还原
        // 具体表单控件类型和布局，这里只做最小可用提示。
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.list_alt, color: textColor),
            const SizedBox(width: 6),
            Text('[表单消息]', style: TextStyle(color: textColor)),
          ],
        );

      case ContentType.CONTENT_TYPE_VIDEO:
        // TODO(rebuild): 反汇编中为空壳（本次读取范围内没有覆盖到这个
        // 分支），按 proto `Content.videoUrl`/`videoDuration` 字段做的最小
        // 可用实现。
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.videocam, color: textColor),
            const SizedBox(width: 6),
            Text(
              '[视频] ${item.content.videoDuration}s',
              style: TextStyle(color: textColor),
            ),
          ],
        );

      case ContentType.CONTENT_TYPE_AUDIO:
        // TODO(rebuild): 同上，反汇编中为空壳，按 proto
        // `Content.audioUrl`/`audioDuration` 字段做的最小可用实现。
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.mic, color: textColor),
            const SizedBox(width: 6),
            Text(
              '${item.content.audioDuration}"',
              style: TextStyle(color: textColor),
            ),
          ],
        );

      case ContentType.CONTENT_TYPE_EXPRESSION:
      case ContentType.CONTENT_TYPE_HTML:
      case ContentType.CONTENT_TYPE_TIP:
      case ContentType.CONTENT_TYPE_POST:
      case ContentType.CONTENT_TYPE_LIVE_VIDEO:
      case ContentType.CONTENT_TYPE_LIVE_AUDIO:
      case ContentType.CONTENT_TYPE_A2UI:
      case ContentType.CONTENT_TYPE_UNKNOWN:
      default:
        // TODO(rebuild): 这几个 ContentType（以及 default 分支兜底的任何
        // 未来新增取值）在本次读取的反汇编截取范围内都没有看到专门的渲染
        // 分支证据，统一退化成纯文本兜底展示，避免因未知类型导致渲染崩溃；
        // 不代表已确认这些类型就是纯文本展示。`ContentType` 是手写的
        // `ProtobufEnum` 子类而非 Dart 原生 `enum`，switch 语句编译器无法
        // 判定穷尽性，必须保留这个 `default` 分支，否则编译期会报
        // "不是所有执行路径都返回值"。
        return Text(
          item.content.text.isNotEmpty ? item.content.text : '[不支持的消息类型]',
          style: TextStyle(color: textColor, fontSize: 15),
        );
    }
  }
}
