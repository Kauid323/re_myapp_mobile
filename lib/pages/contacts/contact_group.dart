// lib/pages/contacts/contact_group.dart
//
// === 反汇编证据 vs 推断（务必先读） ===
//
// `asm/myapp_mobile/pages/contacts/contact_group.dart` 这份反汇编文件里，实际留存下来的
// 只有两个几乎是空壳的数据模型类：
//   - `ContactGroup`（class id 595, size 0x18）：反汇编里只能看到一个默认构造函数体，
//     函数体本身是运行时类型检查相关的桩代码，看不出任何字段赋值。
//   - `ContactFriend`（class id 594, size 0x1c）：反汇编里连构造函数体都没有留下，完全是
//     空壳声明。
// 没有看到任何 Page / State 类的痕迹——说明这次反汇编抓取里，这个文件原本对应的页面 Widget
// 已经被编译器内联/优化掉了，只剩下被 **其它文件** 引用、因此没被裁掉的两个数据模型类。
//
// 但这两个类的真实字段语义，可以从同目录 `mail_group_list.dart`
// （反编译后的真实类名是 `ContactPage`，见该文件）里完整反推出来：
//   - `_contactBody(BuildContext, ContactGroup)`：用一个 `ContactGroup` 渲染"一个分组"的
//     `ListView`（分组标题 + 分组下的成员列表）。
//   - `_friendHeader(ContactGroup)`：渲染分组头（标题 + 展开/收起箭头，用到
//     `images/contacts/contacts_bottom_arrow.png` / `contacts_right_arrow.png` 两个图标）。
//   - `_friendBody(ContactFriend)`：渲染分组里的单条记录。
//   - 有一整段字节码在拼 `ContactGroup(title: "申请/邀请", list: <ContactFriend>[...])`，
//     列表项逐个来自 `FriendRequestListResponse.friendRequests`
//     （`lib/proto/friend.pb.dart` 的 `FriendRequestItem`），字段名
//     recvNickname/recvAvatarUrl/senderNickname/senderAvatarUrl/groupName/groupAvatarUrl/
//     senderId/userId/chatType/typ/chatId/recvId/agree/agreeTime/agreeReason/createTime/
//     createTimeText/requestId 在反汇编里原样当 map key 用，和 proto 字段一一对应。
//   - 另外也看到用 "id"/"name"/"avatarUrl"/"isMine"/"chatType" 这组字段名（对应
//     `AddressBookInfo`），说明常规通讯录分组里的 `ContactFriend` 是从 `AddressBookInfo`
//     映射来的；而 "申请/邀请" 分组里的 `ContactFriend` 是从 `FriendRequestItem` 映射来的。
//
// 综上，本文件把 `ContactGroup` / `ContactFriend` 重建成一个轻量 UI 模型层：
//   - `ContactGroup`：分组标题 + 该分组下的 `ContactFriend` 列表。
//   - `ContactFriend`：按来源分两种（'friend' 来自 `AddressBookInfo`，'invite' 来自
//     `FriendRequestItem`），各自持有原始 proto 对象，对外统一暴露
//     id/title/subtitle/avatarUrl/chatType 等展示字段，页面层不需要写一堆 if/else。
//     `AddressBookInfo` 本身没有 `chatType` 字段（那是 `AddressBookItem`/分组级别的字段），
//     所以 'friend' 类型的 `ContactFriend` 额外从所属 `AddressBookItem.chatType` 带进来。
//
// `ContactGroupPage` 这个页面类本身在反汇编里没有留下任何 Widget 痕迹。最初按 CONTRACT.md
// 第 7 节"每个反汇编参考文件落地一个可运行页面骨架"的任务要求，这里曾经重复实现过一份完整
// 页面；"尽量还原"复核时发现这和 `mail_group_list.dart`（`ContactPage`，有完整反汇编证据）
// 是同一份业务逻辑的两份拷贝，已经把本文件的 `ContactGroupPage` 改成转发到 `ContactPage`
// 的薄包装（见下方类定义），避免以后两边各改一次、迟早改出不一致。
//
// `ContactGroupSection` 这个分组渲染区块本身是真正公共、双方都在用的部分，保留在本文件里。

import 'package:flutter/material.dart';

import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/friend.pb.dart';

import 'mail_group_list.dart';

/// 通讯录分组里的单条记录，来源要么是通讯录本身（[AddressBookInfo]），要么是好友/群邀请
/// （[FriendRequestItem]）。两种来源字段集完全不一样，这里不强行拼成同一个 proto message，
/// 而是各自持有原始对象，对外只暴露统一的展示字段，方便页面统一渲染。
class ContactFriend {
  ContactFriend.fromAddressBook(AddressBookInfo info, ChatType chatType)
      : type = 'friend',
        _info = info,
        _request = null,
        _chatType = chatType;

  ContactFriend.fromRequest(FriendRequestItem request)
      : type = 'invite',
        _info = null,
        _request = request,
        _chatType = null;

  /// 'friend'：来自通讯录；'invite'：来自好友/群邀请。
  final String type;
  final AddressBookInfo? _info;
  final FriendRequestItem? _request;
  final ChatType? _chatType;

  /// 原始通讯录条目，`type == 'friend'` 时非空。
  AddressBookInfo? get addressBookInfo => _info;

  /// 原始好友/群邀请条目，`type == 'invite'` 时非空。
  FriendRequestItem? get requestItem => _request;

  String get id {
    if (_info != null) return _info!.id;
    final FriendRequestItem req = _request!;
    return req.chatId.isNotEmpty ? req.chatId : req.senderId;
  }

  String get title {
    if (_info != null) {
      final AddressBookInfo info = _info!;
      return info.name.isNotEmpty ? info.name : info.nickname;
    }
    final FriendRequestItem req = _request!;
    if (req.groupName.isNotEmpty) return req.groupName;
    return req.senderNickname.isNotEmpty
        ? req.senderNickname
        : req.recvNickname;
  }

  /// 列表项里的一行小字说明；详情页（[ContactDetailPage]）有更细的文案分支，这里只做
  /// 粗粒度提示。
  // TODO(rebuild): `contacts_detail.dart` 的反汇编显示详情页区分了"好友申请" /
  // "申请加入群聊" / "邀你加入群聊" 三种文案（按 typ==2 && chatType==2 / typ==2 /
  // 其它取值三路分支），这里列表项只做了"好友申请"和"群聊申请或邀请"二路，没有逐一还原。
  String get subtitle {
    if (_info != null) return '';
    final FriendRequestItem req = _request!;
    if (req.chatType == ChatType.CT_GROUP) {
      return req.typ.toInt() == 2 ? '申请加入群聊' : '邀请加入群聊';
    }
    return '申请加你为好友';
  }

  String get avatarUrl {
    if (_info != null) return _info!.avatarUrl;
    final FriendRequestItem req = _request!;
    if (req.groupAvatarUrl.isNotEmpty) return req.groupAvatarUrl;
    return req.senderAvatarUrl.isNotEmpty
        ? req.senderAvatarUrl
        : req.recvAvatarUrl;
  }

  ChatType get chatType {
    if (_info != null) return _chatType ?? ChatType.CT_UNKNOWN;
    return _request!.chatType;
  }

  /// 仅 `type == 'invite'` 时有意义：该条申请/邀请是否已经处理过。
  bool get handled => _request != null && _request!.agree.toInt() != 0;
}

/// 通讯录里的一个分组（"申请/邀请"、"用户"、"我加入的群聊"、"机器人"……）。
class ContactGroup {
  ContactGroup({
    required this.title,
    required this.list,
    this.expanded = true,
  });

  final String title;
  final List<ContactFriend> list;

  /// 分组默认是否展开；反汇编 `_friendHeader` 里能看到有一个 bool 字段控制展开箭头方向，
  /// 具体默认值未能从反汇编文本精确还原，这里按"默认全部展开"实现。
  final bool expanded;

  factory ContactGroup.fromAddressBookItem(AddressBookItem item) {
    return ContactGroup(
      title: item.title,
      list: item.list
          .map((AddressBookInfo info) =>
              ContactFriend.fromAddressBook(info, item.chatType))
          .toList(),
    );
  }

  factory ContactGroup.fromFriendRequests(List<FriendRequestItem> items) {
    return ContactGroup(
      title: '申请/邀请',
      list: items.map(ContactFriend.fromRequest).toList(),
    );
  }
}

/// 渲染单个 [ContactGroup] 的可折叠分组区块；同时被 [ContactGroupPage] 和
/// `mail_group_list.dart` 里的 `ContactPage` 复用，避免重复实现分组渲染逻辑。
class ContactGroupSection extends StatefulWidget {
  const ContactGroupSection({
    super.key,
    required this.group,
    required this.onTapFriend,
  });

  final ContactGroup group;
  final ValueChanged<ContactFriend> onTapFriend;

  @override
  State<ContactGroupSection> createState() => _ContactGroupSectionState();
}

class _ContactGroupSectionState extends State<ContactGroupSection> {
  late bool _expanded = widget.group.expanded;

  @override
  Widget build(BuildContext context) {
    final ContactGroup group = widget.group;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 12,
                  height: 12,
                  child: Image.asset(
                    _expanded
                        ? 'images/contacts/contacts_bottom_arrow.png'
                        : 'images/contacts/contacts_right_arrow.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      _expanded
                          ? Icons.keyboard_arrow_down
                          : Icons.keyboard_arrow_right,
                      size: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  group.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '${group.list.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          ...group.list.map((ContactFriend friend) {
            return InkWell(
              onTap: () => widget.onTapFriend(friend),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                child: Row(
                  children: <Widget>[
                    ChatWidgets.buildAvatarWithSizeWidget(
                      friend.avatarUrl,
                      32,
                      id: friend.id,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        friend.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    if (friend.type == 'invite' && friend.handled)
                      const Text(
                        '已处理',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

/// 通讯录首页：合并展示"申请/邀请"分组 + 通讯录分组（用户/群聊/机器人等）。
///
/// **去重说明（"尽量还原"复核时处理）**：这个页面类之前在本文件里有一份独立实现，和
/// `mail_group_list.dart` 里反汇编证据完整保留下来的 `ContactPage` 几乎逐字重复（见上面
/// 文件头注释——反汇编抓取只在 `ContactPage` 那边留下了完整业务逻辑，`contact_group.dart`
/// 这边的页面类本身在反汇编里压根没有痕迹，纯粹是满足"每个反汇编文件都落地一个可运行页面"
/// 的任务要求而补的）。保留两份完全一样的业务逻辑没有任何好处，只会在以后改动时多一处要
/// 同步，所以这里把 `ContactGroupPage` 改成转发到 `ContactPage` 的薄包装，不再重复实现
/// 网络请求/状态管理/跳转逻辑；真正维护只需要改 `mail_group_list.dart` 一处。
class ContactGroupPage extends StatelessWidget {
  const ContactGroupPage({super.key});

  @override
  Widget build(BuildContext context) => const ContactPage();
}
