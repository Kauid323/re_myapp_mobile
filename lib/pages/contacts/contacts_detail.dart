// lib/pages/contacts/contacts_detail.dart
//
// === 反汇编证据 vs 推断 ===
//
// 反汇编文件 `asm/myapp_mobile/pages/contacts/contacts_detail.dart` 里编译后的真实类名是
// `ContactDetailPage`（`class _ContactDetailPageState extends State<ContactDetailPage>`，
// 文件末尾 `class ContactDetailPage extends StatefulWidget`）——**不是**任务描述里给出的
// "ContactsDetailPage"。按任务要求"类名按反汇编里原本的类名来，不要自己改名"，这里用反汇编
// 确认的真实类名 `ContactDetailPage`。
//
// 能从反汇编里确认的业务逻辑：
// - 页面接收的数据是一个 Map（key 直接是字符串字面量，和 proto 字段名完全对应）：
//   "type"（"friend"/"invite"）、"typ"、"chatType"、"name"、"groupName"、
//   "senderNickname"、"senderAvatarUrl"、"recvNickname"、"recvAvatarUrl"、"userId"、
//   "requestId"、"agree"、"createTimeText" ——和 `lib/proto/friend.pb.dart` 的
//   `FriendRequestItem` 字段一一对应，说明这个 Map 本质就是把一个 `FriendRequestItem`
//   摊平传进来的导航参数（上一页是 `mail_group_list.dart`/`ContactPage` 或
//   `mail_list.dart`/`MailListPage`）。这里直接改成接收 `FriendRequestItem` 本身，类型更强、
//   也不用在页面里再做一遍 map 解析。
// - 文案分支（反汇编里能逐字匹配到的字符串常量）：
//   * `typ == 2 && chatType == 2`："好友申请" / "申请加你为好友" / "申请时间"。
//   * `typ == 2`（且不是上面那条）："申请加入" / "申请时间"（标题拼 `groupName`）。
//   * 其它情况："邀你加入" / "邀请时间"（标题拼 `groupName`）。
// - 展示 "ID：" + userId。
// - 两个处理按钮分别调用：
//   * `NetDio.agreeApplyApi(requestId, agree, [reason])`（好友申请 / 入群申请）。
//   * `NetDio.agreeInviteApi(requestId, agree)`（群聊邀请）。
//   处理完成后在反汇编里能看到往 `Global.eventBus`（反汇编叫法）fire 了一个
//   `"conversation_list_reload"` 事件（和 `common/global.dart` 里文档化的 `TransEvent`
//   载体——`(type, data)`——完全吻合），用于通知会话列表刷新未读数。
// - 图片资源：`images/contacts/contacts_bg.png`（背景）、
//   `images/contacts/contacts_btn.png` / `contacts_btn2.png`（同意/忽略按钮背景）——二进制
//   图片本身按 CONTRACT.md 第 0 节第 3 条不处理，这里用 Material 按钮代替。
// - 头像请求带了 `Referer: http://myapp.jwznb.com` 请求头；这是 `CachedNetworkImage` 的
//   httpHeaders 参数，属于图片加载细节，这里先不接入（不影响编译/基本可用性），用
//   TODO 标注。
//
// TODO(rebuild): 反汇编里 `typ`/`chatType` 字段具体的枚举取值含义（除了确认 "typ==2" 这个
// 分支点）没能从 `common.pbenum.dart` 之外的地方进一步确认，这里按反汇编里唯一能确认的
// 分支条件重建判断逻辑，不保证覆盖了所有原始取值组合。

import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/friend.pb.dart';

/// 好友申请 / 入群申请 / 群聊邀请的详情处理页。
class ContactDetailPage extends StatefulWidget {
  const ContactDetailPage({super.key, required this.request});

  /// 反汇编里是摊平的 Map 导航参数，这里直接用强类型的 proto 消息代替。
  final FriendRequestItem request;

  @override
  State<ContactDetailPage> createState() => _ContactDetailPageState();
}

class _ContactDetailPageState extends State<ContactDetailPage> {
  late FriendRequestItem _request = widget.request;
  bool _submitting = false;

  bool get _isGroupRelated => _request.chatType == ChatType.CT_GROUP;

  /// 反汇编里唯一能确认的分支条件：`typ == 2` 代表"申请"，其它取值代表"邀请"。
  bool get _isApply => _request.typ.toInt() == 2;

  String get _title {
    if (!_isGroupRelated) return '好友申请';
    return _isApply ? '入群申请' : '群聊邀请';
  }

  String get _subtitle {
    if (!_isGroupRelated) return '申请加你为好友';
    final String groupName = _request.groupName;
    if (_isApply) {
      return groupName.isNotEmpty ? '申请加入 $groupName' : '申请加入群聊';
    }
    return groupName.isNotEmpty ? '邀你加入 $groupName' : '邀你加入群聊';
  }

  String get _timeLabel => _isApply ? '申请时间' : '邀请时间';

  String get _displayName {
    if (_request.senderNickname.isNotEmpty) return _request.senderNickname;
    return _request.recvNickname;
  }

  String get _avatarUrl {
    if (_isGroupRelated && _request.groupAvatarUrl.isNotEmpty) {
      return _request.groupAvatarUrl;
    }
    if (_request.senderAvatarUrl.isNotEmpty) return _request.senderAvatarUrl;
    return _request.recvAvatarUrl;
  }

  bool get _handled => _request.agree.toInt() != 0;

  Future<void> _handle(bool agree) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      if (_isGroupRelated && !_isApply) {
        await NetDio.instance.agreeInviteApi(
          requestId: _request.requestId.toInt(),
          agree: agree,
        );
      } else {
        await NetDio.instance.agreeApplyApi(
          requestId: _request.requestId.toInt(),
          agree: agree,
        );
      }
      // 对应反汇编里处理完成后触发的 "conversation_list_reload" 事件，通知会话列表刷新。
      Global.eventBus.fire(const TransEvent('conversation_list_reload', ''));
      if (!mounted) return;
      setState(() {
        _request = _request.clone()..agree = Int64(agree ? 1 : 2);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(agree ? '已同意' : '已忽略')),
      );
    } on NetException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Center(child: ChatWidgets.buildAvatarWithSizeWidget(_avatarUrl, 72)),
          const SizedBox(height: 12),
          Center(
            child: Text(
              _displayName,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          Center(child: Text(_subtitle)),
          if (_request.userId.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Center(
              child: Text(
                'ID：${_request.userId}',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Center(
            child: Text(
              '$_timeLabel：${_request.createTimeText.isNotEmpty ? _request.createTimeText : '-'}',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 24),
          if (!_handled)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                OutlinedButton(
                  onPressed: _submitting ? null : () => _handle(false),
                  child: const Text('忽略'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _submitting ? null : () => _handle(true),
                  child: const Text('同意'),
                ),
              ],
            )
          else
            Center(
              child: Text(
                _request.agree.toInt() == 1 ? '已同意' : '已忽略',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
        ],
      ),
    );
  }
}
