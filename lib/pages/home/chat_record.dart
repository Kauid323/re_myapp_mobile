import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/home/conversation_detail.dart';

/// 单条聊天记录搜索结果。
///
/// proto 里没有为 `v1/search/chat-search` 定义专门的 message（见
/// `lib/net/apis.dart::chatSearchApi` 的 TODO 注释，这个接口走的是
/// json dio 实例 + `Map<String, dynamic>`），所以这里不是从某个
/// `.pb.dart` 里拿字段，而是从反汇编 `chat_record.dart::_buildRecordItem`
/// （地址 0x6d5e38）里完整摊开读到的真实字符串字面量字段名重建：
/// - `avatarUrl`：喂给 `CachedNetworkImage`（反汇编里能看到配套的
///   `Referer: http://myapp.jwznb.com` 请求头）；
/// - `name`：喂进 `_interpolateSingle` 拼进一个 `Text`；
/// - `timeText`：同样喂进 `_interpolateSingle` 拼进另一个 `Text`
///   （不是时间戳，是服务端已经格式化好的文本）；
/// - `content_type`：有一次相等比较（比较指令本身走的是动态分发调用，反汇编
///   文本里没能摊开读出具体比较目标；但已确认 `full.proto` 的 `ContentType` enum
///   里 `CONTENT_TYPE_FILE = 4`，和堆对象字面量转储 `objs.txt` 里
///   `Obj!ContentType@895de1` 记录的 `off_8: int(0x4), off_10:
///   "CONTENT_TYPE_FILE"` 完全吻合，详见下方 [isFileMessage] 文档），为真时展示字面量
///   `"[文件]"` 兜底文案，否则展示 `content` 字段本身；
/// - `content`：消息内容纯文本。
/// - `chatId` / `chatType`：反汇编 0x6d6fc8 / 0x6d7010（以及另一处
///   0x6d6b10 / 0x6d6b58）两次都能看到这两个字符串字面量被读取，说明
///   每条搜索结果都带着自己的会话 ID / 类型，用于点击后跳转。
///
/// TODO(rebuild): 除了这 6 个字段，反汇编里还有其它取值但未能在本次
/// 阅读范围内摊开确认具体字符串字面量（例如 msgId／sender 相关），这里
/// 只还原了已经确认的字段，没有确认的字段不臆造。
class ChatSearchResultItem {
  const ChatSearchResultItem({
    required this.chatId,
    required this.chatType,
    required this.name,
    required this.avatarUrl,
    required this.content,
    required this.contentType,
    required this.timeText,
  });

  final String chatId;

  /// 对应 proto `ChatType` 枚举的 `value`。
  final int chatType;
  final String name;
  final String avatarUrl;
  final String content;

  /// 原始 `content_type` 字段值；具体是字符串形式的 contentType 名字
  /// 还是数字字符串，反汇编没能确认，这里原样保留成 [String]，不强行
  /// 转成 proto 的 `ContentType` 枚举。
  final String contentType;
  final String timeText;

  factory ChatSearchResultItem.fromJson(Map<String, dynamic> json) {
    return ChatSearchResultItem(
      chatId: json['chatId']?.toString() ?? '',
      chatType: int.tryParse(json['chatType']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      avatarUrl: json['avatarUrl']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      contentType: json['content_type']?.toString() ?? '',
      timeText: json['timeText']?.toString() ?? '',
    );
  }

  /// 对应反汇编里那次 `content_type` 相等比较：为真时展示 `"[文件]"`
  /// 兜底文案而不是 `content` 本身。
  ///
  /// **已确认**（二次复核，依据堆对象字面量转储 `objs.txt`，不再是推测/旁证）：
  /// 那次比较指令本身走的是按接收者 class id 索引的动态分发调用，反汇编文本确实
  /// 没有直接摊开显示被比较的字面量，这部分依旧没法从文本反汇编直接反查。但
  /// `objs.txt` 里完整转储了 `full.proto` 对应的 `ContentType` protobuf enum 全部
  /// 6 个规范实例的字面量，其中 `Obj!ContentType@895de1` 记录的是
  /// `off_8: int(0x4), off_10: "CONTENT_TYPE_FILE"`，和 `full.proto` 第 46 行
  /// `CONTENT_TYPE_FILE = 4;` 的官方定义完全吻合——这是协议枚举定义本身，不是对
  /// 某条反汇编指令目标值的间接推测。加上此前在同文件搜索类型下拉筛选器里找到的
  /// `{"文件","4"}` 字面量旁证，两份证据一致：`content_type` 为 `4`（即
  /// `CONTENT_TYPE_FILE`）时判定为文件类消息。
  bool get isFileMessage =>
      contentType == 'CONTENT_TYPE_FILE' || contentType == '4';
}

/// 聊天记录搜索页。
///
/// 对应反汇编 `pages/home/chat_record.dart` 的
/// `class ChatRecordPage extends StatefulWidget` +
/// `_ChatRecordPageState`（反汇编里能确认的结构）：
/// - `_buildTextField()`（0x6d66e4）：一个 `TextField`，输入变化时调用
///   `NetDio().chatSearchApi()`（反汇编里两处独立调用链 0x6d7144 /
///   0x6d6c00，分别对应"输入变化触发搜索"和"下拉刷新/翻页再次触发搜索"
///   两种场景，具体触发时机细节在本次阅读范围内未能 100% 区分，这里按
///   最小可用实现合并成"输入提交时搜索一次"）；
/// - `_buildResultListView()`（0x6d652c）：`ListView.builder` 包一层
///   `Container(padding) + Expanded`，`shrinkWrap: true` 并传了
///   `controller`（反汇编常量列表 `[controller, shrinkWrap]` 能直接
///   看到这两个具名参数）；
/// - `_buildRecordItem()`（0x6d5e38）：单条结果的 UI，字段依据见
///   [ChatSearchResultItem] 的文档注释。
///
/// 这里按任务要求把 [ChatRecordPage] 改成 `ConsumerStatefulWidget`
/// （反汇编原始是普通 `StatefulWidget`，因为原文件没有用到 riverpod；
/// 改成 Consumer 版本是为了和工程里其它新页面保持一致的基类约定，属于
/// 主动选择，不是反汇编证据，这里特别说明，避免误认为是还原出来的事实）。
class ChatRecordPage extends ConsumerStatefulWidget {
  const ChatRecordPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ChatRecordPage> createState() => _ChatRecordPageState();
}

class _ChatRecordPageState extends ConsumerState<ChatRecordPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<ChatSearchResultItem> _results = <ChatSearchResultItem>[];
  bool _searching = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// 对应反汇编 `NetDio().chatSearchApi()` 调用链（0x6d7144 /
  /// 0x6d6c00）。接口本身走 json dio 实例，响应体解析方式参考
  /// `lib/utils/websocket.dart::openConnect` 里已经验证过的
  /// `{"code":0,"data":{...}}` 外层结构。
  ///
  /// 复核已确认：外层字段名就是 `data` 接 `list`，不是推断。反汇编里
  /// 这两次调用链（0x6d6c9c~0x6d6cc0 和 0x6d6d0c~0x6d6d30，对应两处
  /// 触发搜索的调用路径）都能直接读到连续两次 map 取值的字符串字面量
  /// `"data"` 后紧跟 `"list"`（`[pp+0x1da0] "data"` / `[pp+0x1e648]
  /// "list"`），即 `decoded['data']['list']`，和下面的解析代码一致。
  Future<void> _doSearch(String keyword) async {
    final String trimmed = keyword.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _results = <ChatSearchResultItem>[];
        _error = null;
      });
      return;
    }
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final dynamic response = await NetDio().chatSearchApi(keyword: trimmed);
      final dynamic rawData = response is Map ? response : response.data;
      dynamic decoded = rawData;
      if (decoded is String) {
        try {
          decoded = jsonDecode(decoded);
        } catch (_) {
          // TODO(rebuild): 解析失败时的具体处理方式未能从反汇编确认。
        }
      }
      List<dynamic> list = const <dynamic>[];
      if (decoded is Map) {
        final dynamic data = decoded['data'];
        if (data is Map && data['list'] is List) {
          list = data['list'] as List<dynamic>;
        } else if (data is List) {
          list = data;
        }
      }
      _results = list
          .whereType<Map>()
          .map((dynamic e) =>
              ChatSearchResultItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      _error = e.toString();
      _results = <ChatSearchResultItem>[];
    } finally {
      if (mounted) {
        setState(() => _searching = false);
      }
    }
  }

  Widget _buildTextField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: '搜索聊天记录',
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          filled: true,
        ),
        onSubmitted: _doSearch,
      ),
    );
  }

  /// 单条搜索结果；字段来源见 [ChatSearchResultItem] 文档注释。
  Widget _buildRecordItemWidget(ChatSearchResultItem item) {
    return InkWell(
      onTap: () => _openConversation(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: ChatWidgets.buildAvatarWithSizeWidget(
                item.avatarUrl,
                27,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          item.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 25),
                      Text(
                        item.timeText,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 290),
                    child: SelectableText(
                      item.isFileMessage ? '[文件]' : item.content,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 点击结果跳转到对应会话；具体定位到消息位置的能力（反汇编里没能
  /// 确认 `_buildRecordItem` 之外是否还有单独的"定位到这条消息"逻辑，
  /// 比如传 msgId 给会话详情页滚动过去）未能从本次阅读范围确认，这里
  /// 先只做"跳转进这个会话"的最小可用实现。
  ///
  /// TODO(rebuild): 如果以后 `ConversationDetailPage` / `MessageListPage`
  /// 支持"定位到指定 msgId"，这里应该把 msgId 一起传过去。
  void _openConversation(ChatSearchResultItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ConversationDetailPage(
          chatId: item.chatId,
          chatType: item.chatType,
          title: item.name,
        ),
      ),
    );
  }

  Widget _buildResultListView() {
    if (_searching) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_results.isEmpty) {
      return Center(
        child: Text(_error != null ? '搜索失败: $_error' : '暂无搜索结果'),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(0),
      child: ListView.builder(
        controller: _scrollController,
        shrinkWrap: true,
        itemCount: _results.length,
        itemBuilder: (BuildContext context, int index) =>
            _buildRecordItemWidget(_results[index]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('聊天记录')),
      body: Column(
        children: <Widget>[
          _buildTextField(),
          Expanded(child: _buildResultListView()),
        ],
      ),
    );
  }
}
