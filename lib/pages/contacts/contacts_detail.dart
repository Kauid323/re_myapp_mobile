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
// === 2026-12-27 云湖 1.0.12+13 版本更新（对比新反汇编目录
// `out/asm/myapp_mobile/pages/contacts/` 与旧目录 `fby/asm/myapp_mobile/pages/contacts/`，
// 新堆转储 `out/objs.txt`） ===
//
// 本次新版反汇编该文件从 5229 行变为 5526 行（+297 行），比对后确认是两处**独立**的真实业务
// 变化（而不是单纯重编译噪音——字符串字面量、调用的 package 符号都能对应到新增的真实分支）：
//
// 1. 标题/副标题/时间标签分支（原来在一个叫 `_buildRightInvite` 的方法里，新反汇编里这个方法
//    名直接可见）。旧版本的判断树（按 `typ`/`chatType` 两个字段）是：
//      - typ==2 && chatType==2 → "好友申请" / "申请加你为好友" / "申请时间"
//      - typ==2 && chatType==4 → "申请加入"（+groupName）/ "申请时间"
//      - typ==4 && chatType==2 → "邀你加入"（+groupName）/ "邀请时间"
//      - 其它 → 空字符串
//    新版本里这棵判断树变成：
//      - typ==2 && chatType==2 → 不变（好友申请）
//      - typ==2 && chatType==4 → 不变（申请加入）
//      - **typ==4 → "邀你加入"（+groupName）/ "邀请时间"**（反汇编里确认这一支不再检查
//        chatType==2，只看 typ==4 本身就直接走邀请分支——这是实打实的条件放宽，不是我们编的）
//      - **新增 typ==6 → "已解散"（+groupName）/ "解散时间"**（反汇编里能看到全新的
//        "已解散"/"解散时间" 字符串常量和对应分支，旧版本这个分支走的是空字符串兜底）
//    代码里的 `chatType` 字段按原始发现用的是数值 2/4，而不是 proto `ChatType` 枚举里存在的
//    具名值（`ChatType` 目前只定义了 0~3），这里按"这些比较其实是对裸整数值的比较，不要求是
//    `ChatType.values` 里已命名的常量"来理解，用 `.value` 取原始 int 比较，不强行套用
//    `ChatType.CT_GROUP` 这类具名判断。
//
// 2. 处理状态徽标（另一个独立的方法，根据 `agree` 字段而不是 `typ`/`chatType` 字段分支）。
//    通过新反汇编里引用的常量对象在新堆转储 `out/objs.txt` 里查到了明文：
//      - agree==2 → "已通过"（高亮色 0xff9074f4，即主题色）
//      - agree==4 → "已拒绝"（灰色 0xffa8a8aa）
//      - **新增 agree==6 → "已过期"（灰色）**
//      - **新增 agree==8 → "已解散"（灰色）**
//    旧版本这段逻辑里只有 agree==2 / agree==4 两个分支（用 `diff` 精确比对过旧反汇编此处的
//    跳转结构，确认旧版本在 agree==4 分支判断失败后直接跳到构建 Row 控件，没有再检查更多
//    取值）。这说明 `agree` 实际上是一个状态码而不是单纯的布尔：0（或未设置）=待处理，
//    2=已通过，4=已拒绝，6=已过期（新），8=已解散（新）。`NetDio.agreeApplyApi`/
//    `agreeInviteApi` 的请求体仍然按 CONTRACT 现有约定传 0/1（反汇编没有证据表明请求体
//    格式变了），只是服务端返回/下发的 `FriendRequestItem.agree` 字段用更细的状态码表示处理
//    结果，这里按状态码重写展示逻辑，不再用"非 0 即已处理，已处理就显示已同意/已忽略"这种过于
//    简化的二元逻辑。
//
// === 以下是本文件原有、本次未变的证据（仍然成立） ===
//
// - 页面接收的数据是一个 Map（key 直接是字符串字面量，和 proto 字段名完全对应）：
//   "type"（"friend"/"invite"）、"typ"、"chatType"、"name"、"groupName"、
//   "senderNickname"、"senderAvatarUrl"、"recvNickname"、"recvAvatarUrl"、"userId"、
//   "requestId"、"agree"、"createTimeText" ——和 `lib/proto/friend.pb.dart` 的
//   `FriendRequestItem` 字段一一对应，说明这个 Map 本质就是把一个 `FriendRequestItem`
//   摊平传进来的导航参数（上一页是 `mail_group_list.dart`/`ContactPage` 或
//   `mail_list.dart`/`MailListPage`）。这里直接改成接收 `FriendRequestItem` 本身，类型更强、
//   也不用在页面里再做一遍 map 解析。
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
// TODO(rebuild): "已解散"（typ==6）这个分类下，点击同意/忽略按钮应该调用哪个接口、按钮是否
// 应该直接隐藏，反汇编里没能找到直接证据（没能定位到这个分支下按钮可见性判断的具体字节码），
// 这里按"群已解散、没有可以同意/忽略的对象"的业务常理，选择隐藏处理按钮，这是推断不是确认。
// TODO(rebuild): `agree` 字段状态码只確认了 0(推断)/2/4/6/8 五个取值对应的文案，中间的奇数
// 取值（1/3/5/7）以及是否还有更大的取值，反汇编没有覆盖到，不做推测。

import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/friend.pb.dart';

/// 好友申请 / 入群申请 / 群聊邀请 / 群解散通知的详情处理页。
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

  int get _typ => _request.typ.toInt();

  /// 原始反汇编比较的是裸整数值（2/4），不是 `ChatType.values` 里已命名的常量，这里按
  /// `.value` 取原始 int 比较，避免强行套用 `ChatType.CT_GROUP` 这类具名判断。
  int get _chatTypeValue => _request.chatType.value;

  bool get _isFriendApply => _typ == 2 && _chatTypeValue == 2;
  bool get _isGroupApply => _typ == 2 && _chatTypeValue == 4;
  // 1.0.12+13 新版反汇编确认：这一支不再要求 chatType==2，只看 typ==4。
  bool get _isGroupInvite => _typ == 4;
  // 1.0.12+13 新增分支：群已解散通知。
  bool get _isGroupDissolved => _typ == 6;

  bool get _isGroupRelated =>
      _isGroupApply || _isGroupInvite || _isGroupDissolved;

  String get _title {
    if (_isFriendApply) return '好友申请';
    if (_isGroupApply) return '申请加入';
    if (_isGroupInvite) return '邀你加入';
    if (_isGroupDissolved) return '已解散';
    return '';
  }

  String get _subtitle {
    if (_isFriendApply) return '申请加你为好友';
    if (_isGroupRelated) {
      final String groupName = _request.groupName;
      return groupName.isNotEmpty ? groupName : '群聊';
    }
    return '';
  }

  String get _timeLabel {
    if (_isFriendApply || _isGroupApply) return '申请时间';
    if (_isGroupInvite) return '邀请时间';
    if (_isGroupDissolved) return '解散时间';
    return '';
  }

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

  int get _agree => _request.agree.toInt();

  /// 1.0.12+13 新版反汇编确认：`agree` 是状态码而不是布尔值。对应文案从新堆转储
  /// `out/objs.txt` 里的常量对象明文核实：2=已通过(高亮) / 4=已拒绝(灰) /
  /// 6=已过期(灰，新) / 8=已解散(灰，新)。0 视为待处理（未在堆转储里找到对应的
  /// Text 常量，按"没有任何分支命中就不显示徽标"处理）。
  String? get _statusLabel {
    switch (_agree) {
      case 2:
        return '已通过';
      case 4:
        return '已拒绝';
      case 6:
        return '已过期';
      case 8:
        return '已解散';
      default:
        return null;
    }
  }

  Color get _statusColor =>
      _agree == 2 ? const Color(0xff9074f4) : const Color(0xffa8a8aa);

  bool get _pending => _statusLabel == null;

  /// 群已解散通知没有可以同意/忽略的对象；反汇编没能找到这个分支下按钮可见性判断的具体
  /// 字节码，这里按业务常理隐藏按钮，属于推断。
  bool get _showActions => _pending && !_isGroupDissolved;

  Future<void> _handle(bool agree) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      if (_isGroupInvite) {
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
        // 本地按 2(已通过)/4(已拒绝) 乐观更新；真实状态码（含 6/8）以下次刷新从服务端为准。
        _request = _request.clone()..agree = Int64(agree ? 2 : 4);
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
      appBar: AppBar(title: Text(_title.isEmpty ? '详情' : _title)),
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
          if (_subtitle.isNotEmpty) Center(child: Text(_subtitle)),
          if (_request.userId.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Center(
              child: Text(
                'ID：${_request.userId}',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ],
          if (_timeLabel.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Center(
              child: Text(
                '$_timeLabel：${_request.createTimeText.isNotEmpty ? _request.createTimeText : '-'}',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ],
          const SizedBox(height: 24),
          if (_showActions)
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
          else if (_statusLabel != null)
            Center(
              child: Text(
                _statusLabel!,
                style: TextStyle(color: _statusColor),
              ),
            ),
        ],
      ),
    );
  }
}
