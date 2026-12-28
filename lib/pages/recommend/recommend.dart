// 本文件是基于已落地真实文件（net/apis.dart 的 getUserRecommendApi）和 Dart AOT
// 反汇编痕迹（asm/myapp_mobile/pages/recommend/recommend.dart）重建的可编译实现，
// 不是对原 APK 的逐字节还原。反汇编注释/汇编片段均未照抄，只提取了：
// 类名（RecommendPage/_RecommendPageState）、调用的 API（getUserRecommendApi，
// 在 `initState` 里调用）、响应体里能确认的字段名
// （"code"/"data"/"botList"/"groupList"/"avatarUrl"/"nickname"/
// "introduction"/"isAdd"/"isApply"/"chatId"）、列表项上出现的操作文案
// （"请求已发送"）、以及大致的 UI 结构（`ListView.builder`，
// `physics`/`shrinkWrap` 两个具名参数）。

import 'package:flutter/material.dart';

import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/home/conversation_detail.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';

/// 单条推荐项（机器人或群），由 [RecommendPage] 内部使用。
///
/// 对应反汇编里能确认的字段名：`avatarUrl`、`nickname`、`introduction`
/// （反汇编里同时出现单数 "introduction" 和复数 "introductions"，这里统一用
/// 单数字段名，复数形式推测是外层列表 key，不是单条数据的字段）、
/// `chatId`、`isAdd`（是否已经是好友/已加入）、`isApply`（是否已经申请中，
/// 对应点击后 "请求已发送" 这个反汇编里能直接读到的文案）。
class RecommendItem {
  // 不能是 const 构造函数：isAdd/isApply 是可变字段（申请成功后要在原地更新
  // 这两个布尔值，不重新创建整个对象），之前标了 const 但这是矛盾的，
  // dart 编译器本来就会拒绝——这不是反汇编证据，是纯粹的笔误。
  RecommendItem({
    required this.chatId,
    required this.nickname,
    required this.avatarUrl,
    required this.introduction,
    required this.isBot,
    this.isAdd = false,
    this.isApply = false,
  });

  factory RecommendItem.fromJson(Map<String, dynamic> json, {required bool isBot}) {
    return RecommendItem(
      chatId: (json['chatId'] ?? json['botId'] ?? json['groupId'] ?? '')
          .toString(),
      nickname: (json['nickname'] ?? json['name'] ?? '') as String,
      avatarUrl: (json['avatarUrl'] ?? '') as String,
      introduction:
          (json['introduction'] ?? json['introductions'] ?? '') as String,
      isBot: isBot,
      isAdd: _truthy(json['isAdd']),
      isApply: _truthy(json['isApply']),
    );
  }

  static bool _truthy(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is num) return value != 0;
    final String text = value.toString().toLowerCase();
    return text == 'true' || text == '1' || text == '2';
  }

  final String chatId;
  final String nickname;
  final String avatarUrl;
  final String introduction;

  /// true 表示来自响应里的 "botList"，false 表示来自 "groupList"。
  final bool isBot;

  bool isAdd;
  bool isApply;
}

/// 推荐关注列表页：展示推荐关注的机器人 / 群，可以直接申请加入。
///
/// 对应反汇编 `pages/recommend/recommend.dart` 里的
/// `class RecommendPage extends StatefulWidget`（class id 2339，const
/// constructor）。
class RecommendPage extends StatefulWidget {
  const RecommendPage({super.key});

  @override
  State<RecommendPage> createState() => _RecommendPageState();
}

class _RecommendPageState extends State<RecommendPage> {
  bool _loading = true;
  String? _error;
  List<RecommendItem> _items = const [];

  @override
  void initState() {
    super.initState();
    // 对应反汇编 `_RecommendPageState::initState` 里直接调用
    // `NetDio().getUserRecommendApi()`。
    _loadRecommend();
  }

  Future<void> _loadRecommend() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await NetDio.instance.getUserRecommendApi();
      final dynamic raw = response.data;
      final Map<String, dynamic>? body = raw is Map<String, dynamic>
          ? raw
          : (raw is Map ? Map<String, dynamic>.from(raw) : null);
      final int statusCode = (body?['code'] as num?)?.toInt() ?? -1;
      if (statusCode != 1) {
        throw Exception((body?['msg'] as String?) ?? '获取推荐列表失败');
      }
      final dynamic rawData = body?['data'];
      final Map<String, dynamic>? data = rawData is Map<String, dynamic>
          ? rawData
          : (rawData is Map ? Map<String, dynamic>.from(rawData) : null);
      final List<dynamic> botList = (data?['botList'] as List<dynamic>?) ?? const [];
      final List<dynamic> groupList = (data?['groupList'] as List<dynamic>?) ?? const [];
      final List<RecommendItem> items = [
        ...botList.map((e) => RecommendItem.fromJson(
              Map<String, dynamic>.from(e as Map),
              isBot: true,
            )),
        ...groupList.map((e) => RecommendItem.fromJson(
              Map<String, dynamic>.from(e as Map),
              isBot: false,
            )),
      ];
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  /// 点击"加入/关注"：`net-rebuild` 任务核对 `full.proto` 的 `FriendRequestItem`
  /// 后确认 `v1/friend/apply` 是"加好友"和"申请加群"共用的同一个接口，用
  /// `ChatType` 区分目标，不是两个独立接口。机器人走 `CT_P2P`（和加好友同一种
  /// 目标类型），群聊走 `CT_GROUP`。之前的版本只做了本地状态+Toast 的假提交，
  /// 现在改成真实调用 `applyFriendApi`。
  Future<void> _onApply(RecommendItem item) async {
    final ChatType chatType = item.isBot ? ChatType.CT_P2P : ChatType.CT_GROUP;
    try {
      await NetDio.instance.applyFriendApi(
        chatId: item.chatId,
        chatType: chatType,
      );
      if (!mounted) return;
      setState(() {
        item.isApply = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        // "请求已发送" 是反汇编里能直接读到的原文。
        const SnackBar(content: Text('请求已发送')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('申请失败：$e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 标题文案：objs.txt 里 Obj!Text@8a6481 的真实字面量就是"推荐"两个字，
      // 不是"推荐关注"（之前按业务语义补的词，已改正）。
      appBar: AppBar(title: const Text('推荐')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadRecommend, child: const Text('重试')),
          ],
        ),
      );
    }
    final List<RecommendItem> bots =
        _items.where((RecommendItem e) => e.isBot).toList();
    final List<RecommendItem> groups =
        _items.where((RecommendItem e) => !e.isBot).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
      child: ListView(
        children: <Widget>[
          if (groups.isNotEmpty) ...<Widget>[
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                '推荐群聊',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
            ...groups.map(_buildItem),
          ],
          if (bots.isNotEmpty) ...<Widget>[
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                '推荐机器人',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
            ...bots.map(_buildItem),
          ],
        ],
      ),
    );
  }

  Widget _buildItem(RecommendItem item) {
    return GestureDetector(
      onTap: item.isAdd ? () => _toConversationDetail(item) : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            ChatWidgets.buildAvatarWithSizeWidget(
              item.avatarUrl,
              48,
              id: item.chatId,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.nickname,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.introduction.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.introduction,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            _buildActionButton(item),
          ],
        ),
      ),
    );
  }

  void _toConversationDetail(RecommendItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConversationDetailPage(
          chatId: item.chatId,
          chatType: (item.isBot ? ChatType.CT_BOT : ChatType.CT_GROUP).value,
          title: item.nickname,
        ),
      ),
    );
  }

  Widget _buildActionButton(RecommendItem item) {
    const TextStyle statusStyle = TextStyle(
      color: Color(0xFF9074F4),
      fontSize: 12,
      fontWeight: FontWeight.bold,
    );
    if (item.isAdd) {
      return const Text('已进群', style: statusStyle);
    }
    if (item.isApply) {
      return const Text('已申请', style: statusStyle);
    }
    return OutlinedButton(
      onPressed: () => _onApply(item),
      style: OutlinedButton.styleFrom(
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: const Text('申请', style: statusStyle),
    );
  }
}
