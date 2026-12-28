// 本文件是基于已落地真实文件（common/global.dart、net/apis.dart、
// proto/user.pb.dart、proto/medal.pb.dart、common/widget.dart）和 Dart AOT
// 反汇编痕迹重建的"我"/个人中心首屏，不是对原 APK 的逐字节还原。反汇编注释、
// asm 片段均未照抄。
//
// 1.0.12+13 更新（对比新反汇编 out/asm/.../dashboard.dart 与旧版的差异，
// +1044 行，是本次 6 个页面里改动最大的）：
// - 头像/昵称展示不再由本页面自己调 `NetDio.getUserInfoApi()` +
//   `Global.eventBus` 监听 "dashboardReloadHomeData" 来刷新：新反汇编的
//   `_buildHeader()` 用两个 Riverpod `Consumer`，`ref.watch` 了
//   `pages/my_home.dart` 新增的 `userProvider`（类型确凿是
//   `AsyncValue<User>`，反汇编里 `<AsyncValue<User>>` 这个 TypeArguments
//   常量直接可读），本文件对应改成 `ConsumerStatefulWidget`/`ConsumerState`。
// - `initState()` 不再调用 `getUserInfoApi()`，改成只调用新增的
//   `NetDio.getMedalList()`（`v1/user/medal`），`.then()` 回调里把
//   `MedalListResponse.medals` 存进 state 字段并 `setState`，用于新增的
//   `_buildMedalView()`——"我"页新增了一个"勋章墙"，把每个 `Medal.name`
//   渲染成一个带边框圆角的小徽章。
// - 新增"进入官网控制台"入口（反汇编里是独立的一张卡片），点击后用
//   `url_launcher` 的 `canLaunchUrl`/`launchUrl` 打开一个
//   `Uri.https(host, path, {"apptoken": Global.token})`。反汇编证实
//   query 参数键是字面量 "apptoken"、值是 `Global.token`
//   （`THR::field_table_values` 偏移 0x1040，对应 `common/global.dart` 里
//   `Global.token` 的真实静态字段偏移，这个字段名是从反汇编堆转储
//   `out/objs.txt` 里的注释 `// offset: 0x1040` 反查确认的，不是猜的）。
//   但反汇编函数体里全程没有出现host/path 的字符串字面量加载指令
//   （搜了 objs.txt 和反汇编全文都没有 console/控制台 相关域名），没能
//   找到证据确认具体域名和路径——这里保留一个明确标注"未确认"的占位域名，
//   不冒充已验证的真实地址。
// - "添加好友"入口不再是占位 TODO：新反汇编里这个按钮 push 的是
//   `AddFriendRequestPage`（反汇编原名），对应已经由其它子任务落地的
//   `lib/pages/home/friend_add_page.dart` 的 `FriendAddPage`，这里改成真的
//   跳转。
//
// TODO(rebuild): `userProvider` 在 `pages/my_home.dart` 里还没有落地（见该
// 文件现状，目前还是旧版直接调 getUserInfoApi 的实现，不在本次任务
// lib/pages/dashboard/ 的范围内）。这里按反汇编证实的名字/类型直接 import，
// 等 my_home.dart 补上 provider 定义后应该就能编译通过。

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/common/widget.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/dashboard/create_bot.dart';
import 'package:myapp_mobile/pages/dashboard/create_group.dart';
import 'package:myapp_mobile/pages/dashboard/edit_user_avatar.dart';
import 'package:myapp_mobile/pages/dashboard/edit_user_info.dart';
import 'package:myapp_mobile/pages/dashboard/setting.dart';
import 'package:myapp_mobile/pages/home/friend_add_page.dart' show FriendAddPage;
import 'package:myapp_mobile/pages/my_home.dart' show userProvider;
import 'package:myapp_mobile/proto/common/common.pb.dart' show Medal;
import 'package:myapp_mobile/proto/medal.pb.dart' show MedalListResponse;
import 'package:myapp_mobile/proto/user.pb.dart';

/// "我"页 / 个人中心首屏。
///
/// 对应反汇编 `pages/dashboard/dashboard.dart` 的 `DashboardPage`。
/// 1.0.12+13 起改成 `ConsumerStatefulWidget`，因为头像/昵称区域要
/// `ref.watch(userProvider)`。
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  /// 勋章列表，来自 `NetDio.getMedalList()`；拉取完成前为空列表。
  List<Medal> _medals = <Medal>[];

  @override
  void initState() {
    super.initState();
    // 对应反汇编 initState()：只调用新增的 getMedalList()，不再直接调
    // getUserInfoApi()（用户信息改由 userProvider 负责）。
    NetDio.instance.getMedalList().then((MedalListResponse response) {
      if (!mounted) return;
      setState(() {
        _medals = response.medals;
      });
    });
  }

  Future<void> _goCreateGroup() async {
    await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const CreateGroupPage()),
    );
  }

  Future<void> _goCreateBot() async {
    await Navigator.of(context).push<dynamic>(
      MaterialPageRoute<dynamic>(builder: (_) => const CreateBotPage()),
    );
  }

  Future<void> _goEditAvatar() async {
    await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const EditUserAvatarPage()),
    );
  }

  Future<void> _goEditNickname() async {
    await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const EditUserInfoPage()),
    );
  }

  void _goAddFriend() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const FriendAddPage()),
    );
  }

  void _goSetting() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const SettingPage()),
    );
  }

  /// 进入官网控制台。
  ///
  /// 对应反汇编里的 `Uri.https(host, path, {"apptoken": Global.token})` +
  /// `canLaunchUrl`/`launchUrl`。
  ///
  /// TODO(rebuild): 反汇编全程没有出现 host/path 的字符串字面量加载指令，
  /// `out/objs.txt` 堆转储里也搜不到 console/控制台相关域名，没能确认真实
  /// 地址。下面的 `_consoleHost`/`_consolePath` 是未经验证的占位值（和
  /// REST API 同根域名的猜测），不是反汇编证实的，必须在拿到真实域名后
  /// 替换；"apptoken" 这个 query 参数键和取 `Global.token` 做值，这两点是
  /// 反汇编直接证实的，是可信的。
  Future<void> _goConsole() async {
    const String consoleHost = 'www.jwzhd.com'; // TODO(rebuild): 未确认
    const String consolePath = ''; // TODO(rebuild): 未确认
    final Uri uri = Uri.https(consoleHost, consolePath, <String, dynamic>{
      'apptoken': Global.token,
    });
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      BotToast.showText(text: '无法打开控制台');
    }
  }

  /// 头像 + 昵称 + ID 展示区。
  ///
  /// 对应反汇编里的 `_buildHeader()`：用两个 `Consumer` 分别
  /// `ref.watch(userProvider)` 渲染头像（64x64）和 ID 文本。
  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Consumer(
            builder: (BuildContext context, WidgetRef ref, Widget? child) {
              final AsyncValue<User> user = ref.watch(userProvider);
              final String avatarUrl = user.valueOrNull?.avatarUrl ?? '';
              return GestureDetector(
                onTap: _goEditAvatar,
                child: Container(
                  width: 64,
                  height: 64,
                  child: ChatWidgets.buildAvatarWithSizeWidget(
                    avatarUrl,
                    64,
                    id: user.valueOrNull?.userId,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Consumer(
              builder: (BuildContext context, WidgetRef ref, Widget? child) {
                final AsyncValue<User> user = ref.watch(userProvider);
                final User? value = user.valueOrNull;
                final String nickname = value?.nickname ?? '';
                final String userId = value?.userId ?? '';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    GestureDetector(
                      onTap: _goEditNickname,
                      child: Text(
                        nickname.isEmpty ? '修改昵称' : nickname,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID: $userId',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// 勋章墙：把 `_medals` 里每个 [Medal] 渲染成一个带边框圆角的小徽章。
  ///
  /// 对应反汇编里的 `_buildMedalView()`。反汇编里每个徽章只显示一段文本
  /// （$_getSZ 读到的字符串字段），这里用 [Medal.name]，和已落地的
  /// `lib/proto/common/common.pb.dart` 里 `Medal` 的字段语义一致。
  Widget _buildMedalView() {
    if (_medals.isEmpty) {
      return const SizedBox.shrink();
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _medals
          .map(
            (Medal medal) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                border: Border.all(color: Colors.amber.shade200),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                medal.name,
                style: TextStyle(fontSize: 12, color: Colors.amber.shade800),
              ),
            ),
          )
          .toList(growable: false),
    );
  }

  Widget _buildEntryItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 22, color: Colors.grey.shade700),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: children),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: _goSetting,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: _buildHeader(),
          ),
          if (_medals.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: _buildMedalView(),
            ),
          _buildCard(<Widget>[
            _buildEntryItem(
              icon: Icons.person_add_alt_outlined,
              label: '添加好友',
              onTap: _goAddFriend,
            ),
            const Divider(height: 1),
            _buildEntryItem(
              icon: Icons.group_add_outlined,
              label: '创建群聊',
              onTap: _goCreateGroup,
            ),
            const Divider(height: 1),
            _buildEntryItem(
              icon: Icons.smart_toy_outlined,
              label: '创建机器人',
              onTap: _goCreateBot,
            ),
          ]),
          _buildCard(<Widget>[
            _buildEntryItem(
              icon: Icons.open_in_new,
              label: '进入官网控制台',
              onTap: _goConsole,
            ),
          ]),
        ],
      ),
    );
  }
}
