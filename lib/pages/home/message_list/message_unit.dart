import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher_string.dart';

import 'package:myapp_mobile/common/feng_twemoji.dart';
import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/component/photo_preview.dart';
import 'package:myapp_mobile/models/message.dart';
import 'package:myapp_mobile/pages/contacts/user_detail.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/utils/utils.dart';

import 'popup_menu.dart';

/// 单条消息气泡（对应反汇编 `MessageUnitPage` / `_MessageUnitPageState`）。
class MessageUnit extends StatelessWidget {
  const MessageUnit({
    Key? key,
    required this.item,
    this.onLongPress,
    this.onResend,
    this.onReply,
    this.onForward,
  }) : super(key: key);

  final MessageItem item;
  final void Function(MessageItem item)? onLongPress;
  final void Function(MessageItem item)? onResend;
  final void Function(MessageItem item)? onReply;
  final void Function(MessageItem item)? onForward;

  bool get _isSelf =>
      item.senderId.isNotEmpty && item.senderId == Global.userInfo.userId;

  bool get _isBot => item.senderType == SenderType.SENDER_TYPE_BOT;

  @override
  Widget build(BuildContext context) {
    final bool isSelf = _isSelf;
    final Widget avatar = InkWell(
      customBorder: const CircleBorder(),
      onTap: item.senderId.isEmpty
          ? null
          : () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => UserDetailPage(
                    userId: item.senderId,
                    initialNickname: item.senderNickname,
                    initialAvatarUrl: item.senderAvatarUrl,
                  ),
                ),
              );
            },
      child: ChatWidgets.buildAtAvatarWithSizeWidget(
        item.senderAvatarUrl,
        36,
        id: item.senderId,
      ),
    );

    final Widget topRow = Row(
      mainAxisAlignment:
          isSelf ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (isSelf) ...<Widget>[
          Container(
            padding: const EdgeInsets.only(right: 6),
            child: Text(
              Utils.millisecondsTimestampToHrMin(item.sendTime),
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          if (item.senderNickname.isNotEmpty)
            Text(
              item.senderNickname,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
        ] else ...<Widget>[
          if (item.senderNickname.isNotEmpty)
            Text(
              item.senderNickname,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          if (_isBot)
            Container(
              margin: const EdgeInsets.only(left: 4),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF9074F4),
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Text(
                '机器人',
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          Container(
            padding: const EdgeInsets.only(left: 6),
            child: Text(
              Utils.millisecondsTimestampToHrMin(item.sendTime),
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ],
    );

    final Widget block = GestureDetector(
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
      child: _buildMessageBlock(context),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Row(
        mainAxisAlignment:
            isSelf ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (!isSelf) avatar,
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                crossAxisAlignment:
                    isSelf ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  topRow,
                  if (item.sendStatus != MessageSendStatus.success) _status(),
                  block,
                ],
              ),
            ),
          ),
          if (isSelf) avatar,
        ],
      ),
    );
  }

  Widget _status() {
    if (item.sendStatus == MessageSendStatus.sending) {
      return const Padding(
        padding: EdgeInsets.only(top: 4),
        child: SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return GestureDetector(
      onTap: () => onResend?.call(item),
      child: const Padding(
        padding: EdgeInsets.only(top: 4),
        child: Icon(Icons.error, color: Colors.red, size: 18),
      ),
    );
  }

  Widget _buildMessageBlock(BuildContext context) {
    final bool isSelf = _isSelf;
    final Color bubbleColor =
        isSelf ? const Color(0xFF9074F4) : const Color(0xFFFFFFFF);
    final Color textColor = isSelf ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final BorderRadius radius = isSelf
        ? const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.zero,
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(4),
          )
        : const BorderRadius.only(
            topLeft: Radius.zero,
            topRight: Radius.circular(4),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(4),
          );

    Widget bubble(Widget child) {
      return Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
        decoration: BoxDecoration(color: bubbleColor, borderRadius: radius),
        child: child,
      );
    }

    switch (item.contentType) {
      case ContentType.CONTENT_TYPE_TEXT:
        return Column(
          crossAxisAlignment: isSelf
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            bubble(
              FengTwemojiSelectableText(
                item.content.text,
                style: TextStyle(color: textColor, fontSize: 15),
              ),
            ),
            if (item.content.parent.isNotEmpty) _buildParentMessage(),
          ],
        );

      case ContentType.CONTENT_TYPE_IMAGE:
        final String imageUrl = item.content.imageUrl;
        return Container(
          margin: const EdgeInsets.only(top: 4),
          constraints: const BoxConstraints(maxWidth: 200),
          child: ChatWidgets.buildMessageImageWidget(
            imageUrl,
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
          ),
        );

      case ContentType.CONTENT_TYPE_MARKDOWN:
        return Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(4),
          ),
          child: MyMarkdownBody(
            item.content.text,
            onTapLink: _openMarkdownLink,
          ),
        );

      case ContentType.CONTENT_TYPE_FILE:
        return bubble(
          Row(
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
          ),
        );

      case ContentType.CONTENT_TYPE_FORM:
        return bubble(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.list_alt, color: textColor),
              const SizedBox(width: 6),
              Text('[表单消息]', style: TextStyle(color: textColor)),
            ],
          ),
        );

      case ContentType.CONTENT_TYPE_VIDEO:
        return bubble(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.videocam, color: textColor),
              const SizedBox(width: 6),
              Text(
                '[视频] ${item.content.videoDuration}s',
                style: TextStyle(color: textColor),
              ),
            ],
          ),
        );

      case ContentType.CONTENT_TYPE_AUDIO:
        return bubble(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.mic, color: textColor),
              const SizedBox(width: 6),
              Text(
                '${item.content.audioDuration}"',
                style: TextStyle(color: textColor),
              ),
            ],
          ),
        );

      default:
        return bubble(
          Text(
            item.content.text.isNotEmpty ? item.content.text : '[不支持的消息类型]',
            style: TextStyle(color: textColor, fontSize: 15),
          ),
        );
    }
  }

  /// 引用消息预览（对应反汇编新增的 `_buildParentMessage`）。
  Widget _buildParentMessage() {
    return Container(
      margin: const EdgeInsets.only(top: 2),
      padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE3E3E3),
        borderRadius: BorderRadius.circular(4),
      ),
      child: FengTwemojiSelectableText(
        item.content.parent,
        style: const TextStyle(color: Color(0xFF686868), fontSize: 13),
      ),
    );
  }
}

Future<void> _openMarkdownLink(
  String text,
  String? href,
  String title,
) async {
  if (href != null && await canLaunchUrlString(href)) {
    await launchUrlString(href);
  }
}

/// 对应反汇编里的 `MyMarkdownBody`：用 flutter_markdown 渲染 Markdown 文本。
///
/// 缓存解析后的 [MarkdownBody]：Markdown 解析和样式表构建都比较贵，父级重建
/// （例如发送状态变化）时不应该重复解析同一条消息。
class MyMarkdownBody extends StatefulWidget {
  const MyMarkdownBody(this.data, {Key? key, this.onTapLink}) : super(key: key);

  final String data;
  final MarkdownTapLinkCallback? onTapLink;

  @override
  State<MyMarkdownBody> createState() => _MyMarkdownBodyState();
}

class _MyMarkdownBodyState extends State<MyMarkdownBody> {
  Widget? _body;

  @override
  void didUpdateWidget(covariant MyMarkdownBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      _body = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 主题变化时样式表需要重建。
    _body = null;
  }

  @override
  Widget build(BuildContext context) {
    final Widget? cached = _body;
    if (cached != null) return cached;
    final Widget body = MarkdownBody(
      data: widget.data,
      selectable: true,
      onTapLink: widget.onTapLink,
      styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
        p: const TextStyle(color: Colors.black, fontSize: 15),
        a: const TextStyle(color: Color(0xFF9074F4), fontSize: 15),
      ),
    );
    _body = body;
    return body;
  }
}
