import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/contacts/user_detail.dart';
import 'package:myapp_mobile/proto/bot.pb.dart';
import 'package:myapp_mobile/proto/common/common.pb.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/group.pb.dart';
import 'package:myapp_mobile/proto/user.pb.dart';
import 'package:myapp_mobile/utils/qiniu.dart';

/// 群聊/机器人/好友详情页（对应反汇编 `EndDrawerPage`，整页而不是抽屉）。
class EndDrawer extends StatefulWidget {
  const EndDrawer({
    Key? key,
    required this.chatId,
    required this.chatType,
    this.title,
  }) : super(key: key);

  final String chatId;
  final ChatType chatType;
  final String? title;

  @override
  State<EndDrawer> createState() => _EndDrawerState();
}

class ChatInfo {
  ChatInfo({
    this.group,
    this.user,
    this.bot,
    this.groupBots = const <Bot>[],
  });

  final Group? group;
  final User2? user;
  final Bot? bot;
  final List<Bot> groupBots;
}

class _EndDrawerState extends State<EndDrawer> {
  final NetDio _net = NetDio.instance;

  bool _loading = true;
  String? _error;
  ChatInfo? _chatInfo;
  List<GroupMember> _members = <GroupMember>[];
  bool _readHistory = true;
  bool _editingName = false;
  final TextEditingController _nameController = TextEditingController();

  bool get _isGroup => widget.chatType == ChatType.CT_GROUP;
  bool get _isBot => widget.chatType == ChatType.CT_BOT;
  bool get _isP2P => widget.chatType == ChatType.CT_P2P;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.title ?? '';
    _loadChatInfo();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadChatInfo() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_isGroup) {
        await _getGroupInfo();
      } else if (_isBot) {
        await _getBotInfo();
      } else {
        await _getUserInfo();
      }
    } on NetException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _getGroupInfo() async {
    final GroupInfoResponse resp =
        await _net.getGroupInfoApi(groupId: widget.chatId);
    final GroupMemberListResponse memberResp =
        await _net.getGroupMemberListApi(groupId: widget.chatId, size: 50);
    if (!mounted) return;
    setState(() {
      _chatInfo = ChatInfo(group: resp.group, groupBots: resp.bot);
      _members = memberResp.members;
      _readHistory = resp.group.readHistory.toInt() != 0;
      if (resp.group.name.isNotEmpty) _nameController.text = resp.group.name;
    });
    Global.setAvatarUrl(widget.chatId, resp.group.avatarUrl);
    for (final GroupMember m in memberResp.members) {
      Global.setAvatarUrl(m.user.userId, m.user.avatarUrl);
    }
  }

  Future<void> _getUserInfo() async {
    final UserGetResponse resp =
        await _net.getUserInfoById(userId: widget.chatId);
    if (!mounted) return;
    setState(() {
      _chatInfo = ChatInfo(user: resp.user);
      if (resp.user.nickname.isNotEmpty) {
        _nameController.text = resp.user.nickname;
      }
    });
    Global.setAvatarUrl(widget.chatId, resp.user.avatarUrl);
  }

  Future<void> _getBotInfo() async {
    final BotInfoResponse resp = await _net.getBotInfo(id: widget.chatId);
    if (!mounted) return;
    setState(() {
      _chatInfo = ChatInfo(bot: resp.data);
      if (resp.data.botName.isNotEmpty) _nameController.text = resp.data.botName;
    });
    Global.setAvatarUrl(widget.chatId, resp.data.botAvatar);
    try {
      await _net.getInstructionList(botId: widget.chatId);
    } catch (_) {}
  }

  bool get _isOwner {
    final String myUserId = Global.userInfo.userId;
    if (myUserId.isEmpty) return false;
    if (_isGroup) return _chatInfo?.group?.masterId == myUserId;
    if (_isBot) return _chatInfo?.bot?.createBy == myUserId;
    return false;
  }

  void _fireReloadEvents() {
    Global.eventBus.fire(const TransEvent('reload_conversation_list', ''));
  }

  void _finish() {
    final NavigatorState nav = Navigator.of(context);
    nav.pop();
    if (nav.canPop()) nav.pop();
    _fireReloadEvents();
  }

  Future<void> _pickAvatar() async {
    final XFile? picked =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    try {
      final String? key = await Qiniu.upload(picked.path);
      if (key == null) return;
      final String url = Qiniu.genUrlByQiniuKey(key);
      if (_isGroup) {
        await _net.editGroupApi(chatId: widget.chatId, avatarUrl: url);
      } else if (_isBot) {
        await _net.editBotApi(id: widget.chatId, avatarUrl: url);
      }
      Global.setAvatarUrl(widget.chatId, url);
      _fireReloadEvents();
      _loadChatInfo();
    } on NetException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _saveName() async {
    final String name = _nameController.text.trim();
    if (name.isEmpty) return;
    try {
      if (_isGroup) {
        await _net.editGroupApi(chatId: widget.chatId, name: name);
      } else if (_isBot) {
        await _net.editBotApi(id: widget.chatId, name: name);
      }
      _fireReloadEvents();
      if (mounted) setState(() => _editingName = false);
    } on NetException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _toggleReadHistory(bool value) async {
    if (!_isGroup) return;
    setState(() => _readHistory = value);
    try {
      await _net.editGroupApi(chatId: widget.chatId, readHistory: value);
      _fireReloadEvents();
    } on NetException catch (e) {
      if (mounted) {
        setState(() => _readHistory = !value);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _deleteFriend() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmDeleteFriendDialog(),
    );
    if (confirmed != true) return;
    try {
      await _net.deleteFriendApi(userId: widget.chatId);
      if (mounted) _finish();
    } on NetException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _leaveOrDismissGroup() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(_isOwner ? '确认解散' : '确认退出'),
        content: Text(_isOwner ? '解散后群聊将被删除，确定要解散吗？' : '确定要退出群聊吗？'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('确认'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _net.dissmissGroupApi(groupId: widget.chatId);
      if (mounted) _finish();
    } on NetException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _stopOrResumeBot(bool stop) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(stop ? '确认停用' : '确认恢复'),
        content: Text(
          stop ? '停用机器人后，机器人将无法响应消息，确定要停用吗？' : '确定要恢复这个机器人吗？',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(stop ? '确认停用' : '确认恢复'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _net.stopBotApi(id: widget.chatId, isStop: stop);
      if (mounted) _finish();
    } on NetException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  String get _avatarUrl {
    if (_isGroup) return _chatInfo?.group?.avatarUrl ?? '';
    if (_isBot) return _chatInfo?.bot?.botAvatar ?? '';
    return _chatInfo?.user?.avatarUrl ?? '';
  }

  String get _introduction {
    if (_isGroup) return _chatInfo?.group?.introduction ?? '';
    if (_isBot) return _chatInfo?.bot?.botDescription ?? '';
    return '';
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: <Widget>[
          Stack(
            children: <Widget>[
              ChatWidgets.buildAvatarWithSizeWidget(
                _avatarUrl,
                40,
                id: widget.chatId,
              ),
              if (_isOwner)
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _pickAvatar,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0x42000000),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Image.asset(
                        'images/dashboard/dashboard_camera.png',
                        width: 18,
                        height: 14,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.camera_alt,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (!_editingName)
                Flexible(
                  child: Text(
                    _nameController.text,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              else
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: '名称',
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              if (_isOwner)
                IconButton(
                  icon: Icon(
                    _editingName ? Icons.check : Icons.edit,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(),
                  onPressed: _editingName
                      ? _saveName
                      : () => setState(() => _editingName = true),
                ),
            ],
          ),
          const SizedBox(height: 4),
          SelectableText(
            'ID: ${widget.chatId}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySwitch() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: <Widget>[
          const Expanded(
            child: Text('历史消息', style: TextStyle(fontSize: 14)),
          ),
          Switch(
            value: _readHistory,
            activeColor: const Color(0xFF9074F4),
            onChanged: _isOwner ? _toggleReadHistory : null,
          ),
        ],
      ),
    );
  }

  Widget _buildIntro() {
    if (_introduction.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            '简介',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          SelectableText(
            _introduction,
            style: const TextStyle(fontSize: 13, color: Color(0xFF585858)),
          ),
        ],
      ),
    );
  }

  Widget _buildMembers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Row(
            children: <Widget>[
              const SizedBox(width: 14),
              const Text(
                '成员',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 6),
              Text(
                '(${_members.length})',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: _members.length,
          itemBuilder: (BuildContext context, int index) {
            final GroupMember m = _members[index];
            return ListTile(
              dense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
              leading: ChatWidgets.buildAvatarWithSizeWidget(
                  m.user.avatarUrl, 32,
                  id: m.user.userId),
              title: Text(m.user.nickname,
                  style: const TextStyle(fontSize: 13)),
              trailing: m.userLevel == 100
                  ? const Text('群主', style: TextStyle(fontSize: 12))
                  : (m.userLevel == 2
                      ? const Text('管理员', style: TextStyle(fontSize: 12))
                      : null),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => UserDetailPage(
                      userId: m.user.userId,
                      initialNickname: m.user.nickname,
                      initialAvatarUrl: m.user.avatarUrl,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _button(String text, VoidCallback onPressed) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      width: 180,
      height: 32,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFF9074F4),
          primary: const Color(0xFFFBFBFB),
          side: const BorderSide(color: Color(0xFF9074F4)),
          padding: EdgeInsets.zero,
        ),
        child: Text(text, style: const TextStyle(fontSize: 13)),
      ),
    );
  }

  Widget _buildGroupActions() {
    return Column(
      children: <Widget>[
        _button('退出群', _leaveOrDismissGroup),
      ],
    );
  }

  Widget _buildP2PActions() {
    return Column(
      children: <Widget>[
        _button('删除好友', _deleteFriend),
      ],
    );
  }

  Widget _buildBotActions() {
    final Bot? bot = _chatInfo?.bot;
    final bool stopped = (bot?.isStop.toInt() ?? 0) != 0;
    if (!_isOwner) return const SizedBox.shrink();
    return Column(
      children: <Widget>[
        _button(stopped ? '恢复机器人' : '停用机器人',
            () => _stopOrResumeBot(!stopped)),
        _button('删除机器人', () async {
          final bool? confirmed = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('确认删除'),
              content: const Text('删除后将无法恢复，确定要删除这个机器人吗？'),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('取消'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('删除'),
                ),
              ],
            ),
          );
          if (confirmed == true) await _stopOrResumeBot(true);
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? '')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        _buildHeader(),
                        if (_isGroup) ...<Widget>[
                          _buildHistorySwitch(),
                          if (_introduction.isNotEmpty) _buildIntro(),
                          _buildMembers(),
                          _buildGroupActions(),
                        ],
                        if (_isBot) ...<Widget>[
                          if (_introduction.isNotEmpty) _buildIntro(),
                          _buildBotActions(),
                        ],
                        if (_isP2P) _buildP2PActions(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
      ),
    );
  }
}

class ConfirmDeleteFriendDialog extends StatelessWidget {
  const ConfirmDeleteFriendDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('确认停用'),
      content: const Text('确认删除这位好友吗？'),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('确认停用'),
        ),
      ],
    );
  }
}
