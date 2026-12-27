// lib/pages/contacts/mail_list.dart
//
// === 反汇编证据 vs 推断 ===
//
// 反汇编文件 `asm/myapp_mobile/pages/contacts/mail_list.dart` 里编译后的真实类名是
// `MailListPage`（`class _MailListPageState extends State<MailListPage>`，文件末尾
// `class MailListPage extends StatefulWidget`），和任务描述给的名字一致。
//
// 能从反汇编里确认的信息：
// - AppBar 标题字符串 "通讯录"。
// - 搜索框 hint 字符串 "搜索"。
// - 一个 "•" 分隔符字符串（具体用在哪个展示位置没能精确还原，这里按"VIP 标记前缀"这种
//   常见用法推断使用）。
// - 列表点击处理里读取了一个 Map（key 同样是字符串字面量）："type"（"friend"）、"id"、
//   "chatType"、"name"——和 `contact_group.dart` 里 `ContactFriend` 的展示字段完全对应，
//   说明这个页面展示/点击的条目和 `ContactPage`（`mail_group_list.dart`）用的是同一套
//   数据模型，这里直接复用 [ContactGroup]/[ContactFriend]，而不是重新定义一遍字段。
// - 点击条目后有两次 `Navigator.push`（具体目标页面反汇编里的符号信息不完整，只能确认是
//   push，不能确认目标类名），按字段上下文（type=='friend' 分支）推断是跳到用户详情/聊天，
//   这里统一跳转到 [UserDetailPage]，群聊类型的条目用提示占位（和 `ContactPage` 里的处理
//   方式保持一致）。
//
// 综合来看，本页面更像是"通讯录搜索/选择联系人"页：展示扁平化后的全部通讯录条目，支持按
// 昵称搜索，点击跳转到对应的人/机器人详情。

import 'package:flutter/material.dart';

import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/friend.pb.dart';

import 'contact_group.dart';
import 'user_detail.dart';

/// 通讯录搜索页：展示扁平化后的全部通讯录条目，支持按昵称搜索。
class MailListPage extends StatefulWidget {
  const MailListPage({super.key});

  @override
  State<MailListPage> createState() => _MailListPageState();
}

class _MailListPageState extends State<MailListPage> {
  final TextEditingController _searchController = TextEditingController();

  bool _loading = false;
  String? _error;
  List<ContactFriend> _all = const <ContactFriend>[];
  String _keyword = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _keyword = _searchController.text.trim());
    });
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final AddressBookResponse resp =
          await NetDio.instance.addressBookListApi();
      // 同 conversation_list.dart：HTTP 200 不等于业务成功，这里补上 header.code
      // 判断，否则 token 失效这类情况下会被当成"通讯录确实是空的"直接显示空列表。
      if (resp.header.code != CodeStatus.CS_SUCCESS) {
        if (!mounted) return;
        setState(() {
          _error = resp.header.message.isNotEmpty
              ? resp.header.message
              : '通讯录获取失败';
        });
        return;
      }
      final List<ContactFriend> all = <ContactFriend>[];
      for (final AddressBookItem item in resp.list) {
        all.addAll(ContactGroup.fromAddressBookItem(item).list);
      }
      if (!mounted) return;
      setState(() => _all = all);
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

  List<ContactFriend> get _filtered {
    if (_keyword.isEmpty) return _all;
    return _all
        .where(
          (ContactFriend friend) => friend.title.contains(_keyword),
        )
        .toList();
  }

  void _onTap(ContactFriend friend) {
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
        // TODO(rebuild): 反汇编能确认这里会 Navigator.push，但目标页面（群聊会话页）
        // 不在本任务范围内，先用提示占位。
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('群聊页面暂未实现')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('通讯录')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: '搜索',
                filled: true,
                // 堆转储 Obj!EdgeInsets@8c4581 实锤：contentPadding 是
                // EdgeInsets.symmetric(horizontal: 10)（垂直 0），不是默认值，
                // 之前漏加导致搜索框明显偏大。
                contentPadding: EdgeInsets.symmetric(horizontal: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _all.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _all.isEmpty) {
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
    final List<ContactFriend> items = _filtered;
    if (items.isEmpty) {
      return const Center(child: Text('没有找到联系人'));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (BuildContext context, int index) =>
            const Divider(height: 1, indent: 72),
        itemBuilder: (BuildContext context, int index) {
          final ContactFriend friend = items[index];
          return ListTile(
            leading: ChatWidgets.buildAvatarWidget(friend.avatarUrl),
            title: Text(friend.title),
            // 反汇编里出现的 "•" 分隔符，这里按常见用法当作 VIP 标记前缀使用。
            subtitle: (friend.addressBookInfo?.isVip.toInt() ?? 0) != 0
                ? const Text('• VIP')
                : null,
            onTap: () => _onTap(friend),
          );
        },
      ),
    );
  }
}
