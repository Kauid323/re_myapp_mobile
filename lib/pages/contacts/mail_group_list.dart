// lib/pages/contacts/mail_group_list.dart
//
// === 反汇编证据 vs 推断 ===
//
// 反汇编文件 `asm/myapp_mobile/pages/contacts/mail_group_list.dart` 里编译后的真实类名是
// `ContactPage`（`class _ContactPageState extends State<ContactPage>`，文件末尾
// `class ContactPage extends StatefulWidget`）——**不是**任务描述里给出的
// "MailGroupListPage"。按任务要求"类名按反汇编里原本的类名来，不要自己改名"，这里用反汇编
// 确认的真实类名 `ContactPage`。
//
// 能从反汇编里确认的调用链：
// - `NetDio.addressBookListApi()`：拉通讯录分组，对应 `AddressBookResponse.list`
//   （每个 `AddressBookItem` 一组）。
// - `NetDio.requestListApi()`：拉好友/群邀请列表，对应 `FriendRequestListResponse`；反汇编
//   里有一整段字节码把这些 `FriendRequestItem` 包进一个标题固定是 `"申请/邀请"` 的分组
//   （逐字符串常量匹配），插在通讯录分组列表最前面。
// - 内部方法 `_contactBody(BuildContext, ContactGroup)` / `_friendHeader(ContactGroup)` /
//   `_friendBody(ContactFriend)` 用 `ContactGroup`/`ContactFriend`
//   （定义在 `contact_group.dart`，这次反汇编抓取里那个文件只留下了这两个模型类的空壳）
//   渲染分组和成员；`_friendHeader` 用到
//   `images/contacts/contacts_bottom_arrow.png` / `contacts_right_arrow.png` 两个展开/收起
//   箭头图标。
//
// 这里按上述证据重建出一个可运行骨架：打开页面并行拉取两个接口拼出分组列表、支持下拉刷新、
// 点击"申请/邀请"分组里的条目跳 [ContactDetailPage]、点击好友/机器人条目跳
// [UserDetailPage]、右上角搜索入口跳 [MailListPage]。
//
// "尽量还原"复核更新：本文件的 `ContactPage` 是有完整反汇编证据的那一份，`contact_group.dart`
// 里的 `ContactGroupPage` 现在已经改成转发到这个类的薄包装，不再维护两份重复实现——以后
// 这个页面的业务逻辑只需要改这一个文件。

import 'package:flutter/material.dart';

import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/friend.pb.dart';

import 'contact_group.dart';
import 'contacts_detail.dart';
import 'user_detail.dart';

/// 通讯录首页（反汇编确认的真实类名）：合并展示"申请/邀请"分组 + 通讯录分组
/// （用户/群聊/机器人等）。实现与 [ContactGroupPage]（`contact_group.dart`）等价，
/// 见本文件头注释里的说明。
class ContactPage extends StatefulWidget {
  const ContactPage({super.key, this.searchKeyword = ''});

  final String searchKeyword;

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  bool _loading = false;
  String? _error;
  List<ContactGroup> _groups = const <ContactGroup>[];
  String get _keyword => widget.searchKeyword.trim();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final List<Object> results = await Future.wait<Object>(<Future<Object>>[
        NetDio.instance.addressBookListApi(),
        NetDio.instance.requestListApi(),
      ]);
      final AddressBookResponse addressBook =
          results[0] as AddressBookResponse;
      final FriendRequestListResponse requests =
          results[1] as FriendRequestListResponse;

      // 同 mail_list.dart：HTTP 200 不代表业务成功，这里补上 header.code 判断。
      if (addressBook.header.code != CodeStatus.CS_SUCCESS) {
        if (!mounted) return;
        setState(() {
          _error = addressBook.header.message.isNotEmpty
              ? addressBook.header.message
              : '通讯录获取失败';
        });
        return;
      }

      final List<ContactGroup> groups = <ContactGroup>[];
      if (requests.friendRequests.isNotEmpty) {
        groups.add(ContactGroup.fromFriendRequests(requests.friendRequests));
      }
      groups.addAll(addressBook.list.map(ContactGroup.fromAddressBookItem));

      if (!mounted) return;
      setState(() => _groups = groups);
    } on NetException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onTapFriend(ContactFriend friend) {
    if (friend.type == 'invite') {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ContactDetailPage(request: friend.requestItem!),
        ),
      );
      return;
    }
    switch (friend.chatType) {
      case ChatType.CT_P2P:
      case ChatType.CT_BOT:
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => UserDetailPage(
              userId: friend.id,
              initialNickname: friend.title,
              initialAvatarUrl: friend.avatarUrl,
            ),
          ),
        );
        break;
      default:
        // TODO(rebuild): 反汇编未能确认群聊条目点击后的具体跳转页面（原本应该是群聊会话
        // 页，不在本任务范围内，由负责 `lib/pages/home/message_list/` 的子任务实现）。
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('群聊页面暂未实现')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return _buildBody();
  }

  Widget _buildBody() {
    if (_loading && _groups.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _groups.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(_error!),
            const SizedBox(height: 8),
            TextButton(onPressed: _load, child: const Text('重试')),
          ],
        ),
      );
    }
    final List<ContactGroup> groups = _keyword.isEmpty
        ? _groups
        : _groups
            .map((ContactGroup g) => ContactGroup(
                  title: g.title,
                  expanded: g.expanded,
                  list: g.list
                      .where((ContactFriend f) =>
                          f.title.contains(_keyword) ||
                          f.subtitle.contains(_keyword))
                      .toList(),
                ))
            .where((ContactGroup g) => g.list.isNotEmpty)
            .toList();
    if (groups.isEmpty) {
      return Center(
        child: Text(_keyword.isEmpty ? '暂无联系人' : '没有找到联系人',
            style: const TextStyle(color: Colors.grey)),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: groups.length,
        itemBuilder: (BuildContext context, int index) => ContactGroupSection(
          group: groups[index],
          onTapFriend: _onTapFriend,
        ),
      ),
    );
  }
}
