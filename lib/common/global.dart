import 'dart:async';

import 'package:event_bus/event_bus.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/friend.pb.dart';
import 'package:myapp_mobile/proto/user.pb.dart';

/// `TransEvent` 在 `common/global.dart` 的反汇编里确实是空壳声明
/// （class id 601，没有字段/方法信息），但它的真实字段布局可以从
/// **调用方** `websocket2.dart::onMessage` 的字节码里反推出来：
///
/// ```
/// r0 = TransEvent()                 // 分配 TransEvent 实例
/// r0->field_7 = "invite_apply"      // 第 1 个字段 <- cmd 字符串
/// r0->field_b = ""                  // 第 2 个字段 <- 空字符串
/// Global.eventBus.fire(r0)
/// ```
/// （`agree_invite_apply` 分支结构完全一样，只是字符串换成
/// "agree_invite_apply"）。也就是说 TransEvent 实际是一个"携带 cmd
/// 名称 + 一个附加数据字符串"的事件载体，字段顺序是 (type, data)。
/// 这里按这个真实调用证据重建，而不是凭空占位。
class TransEvent {
  const TransEvent(this.type, this.data);

  /// 事件类型，对应反汇编里存进 field_7 的 cmd 字符串
  /// （目前观测到的取值：`invite_apply` / `agree_invite_apply`）。
  final String type;

  /// 附加数据；反汇编两个调用点里都是写入空字符串 `""`，
  /// 没能看到被填入非空值的情况，具体什么时候会有值未能确认。
  final String data;
}
/// 全局单例：持有登录态 token、当前用户信息、事件总线等跨页面共享状态。
///
/// 对应反汇编 `common/global.dart` 中的 `abstract class Global`（class id 600）。
/// 反汇编里的 static late 字段：_prefs / token / userInfo / eventBus / notification /
/// appLifecycleState，方法：init() / saveToken() / saveNotification() / clearProfile() /
/// logout()，这里按 CONTRACT.md 第 4 节的签名重建为可编译实现。
abstract class Global {
  static SharedPreferences? _prefs;

  /// 登录 token；反汇编 `logout()` 中会把它重置为空字符串 `""`。
  static String token = '';

  /// 当前登录用户信息。
  static User userInfo = User();

  /// 全局事件总线，用于 WebSocket 推送 / 本地通知点击 / 页面间通知广播。
  static final EventBus eventBus = EventBus();

  /// 是否开启本地通知。
  static bool notification = true;

  /// App 生命周期状态。
  static AppLifecycleState appLifecycleState = AppLifecycleState.resumed;

  // --- 1.0.12+13 版反汇编新增的六个字段 --------------------------------
  // 旧版本（1.0.4+5）的 Global 完全没有这六个字段；新反汇编里
  // `getFriends()` 方法把通讯录接口返回的列表按 chat_type 分成三组，分别
  // 存进下面这三对 "List + Map"。证据链见 [getFriends] 的注释。
  /// 好友列表（`AddressBookItem.chatType == ChatType.CT_P2P` 的那一组）。
  static List<AddressBookInfo> friends = <AddressBookInfo>[];

  /// 群聊列表（`chatType == ChatType.CT_GROUP` 的那一组）。
  static List<AddressBookInfo> groups = <AddressBookInfo>[];

  /// 机器人列表（`chatType == ChatType.CT_BOT` 的那一组）。
  static List<AddressBookInfo> bots = <AddressBookInfo>[];

  /// 以 `AddressBookInfo.id` 为 key 的好友速查表，和 [friends] 同步更新。
  static Map<String, AddressBookInfo> friendsMap = <String, AddressBookInfo>{};

  /// 以 `AddressBookInfo.id` 为 key 的群聊速查表，和 [groups] 同步更新。
  static Map<String, AddressBookInfo> groupsMap = <String, AddressBookInfo>{};

  /// 以 `AddressBookInfo.id` 为 key 的机器人速查表，和 [bots] 同步更新。
  static Map<String, AddressBookInfo> botsMap = <String, AddressBookInfo>{};

  /// 以用户/群/机器人 id 为 key 的"最新头像 URL"缓存。
  ///
  /// 历史消息里的 senderAvatarUrl、会话列表里的 avatarUrl 都可能停留在旧值；
  /// 各页面统一通过这个表取最新头像，避免同一个用户 id 在不同位置显示新旧两种头像。
  static final Map<String, String> avatarUrlMap = <String, String>{};

  /// 按 id 拆分的头像通知器：只有某个 id 的头像变了才通知订阅了它的头像组件。
  /// 之前用一个全局计数，任何头像变化都会重建所有页面上的所有头像组件，
  /// 进出会话/群成员页时会重复重建整屏内容，造成明显卡顿。
  static final Map<String, ValueNotifier<String?>> _avatarNotifiers =
      <String, ValueNotifier<String?>>{};

  /// 取某个 id 的头像通知器（没有订阅者前不创建，节省内存）。
  static ValueNotifier<String?> avatarNotifierOf(String id) {
    return _avatarNotifiers.putIfAbsent(
      id,
      () => ValueNotifier<String?>(avatarUrlMap[id]),
    );
  }

  /// 记录某个 id 的最新头像（空值忽略）。
  static void setAvatarUrl(String? id, String? url) {
    if (id == null || id.isEmpty || url == null || url.isEmpty) return;
    if (avatarUrlMap[id] == url) return;
    avatarUrlMap[id] = url;
    _avatarNotifiers[id]?.value = url;
  }

  /// 取某个 id 已缓存的最新头像，没有则返回 null。
  static String? avatarUrlOf(String? id) {
    if (id == null || id.isEmpty) return null;
    final String? url = avatarUrlMap[id];
    return (url == null || url.isEmpty) ? null : url;
  }


  static const String _kTokenKey = 'token';
  static const String _kTokenExpireTimeKey = 'tokenExpireTime';

  // TODO(rebuild): 反汇编中 saveNotification()/getBool() 调用用到的 SharedPreferences
  // key 字符串没有在反汇编里以独立常量形式出现（只看到 setBool/getBool 调用本身），
  // 这里用约定俗成的 "notification" 作占位 key，如果以后在别的文件里看到真实 key
  // 字符串，需要同步改过来。
  static const String _kNotificationKey = 'notification';

  /// token 有效期（毫秒）。
  ///
  /// 反汇编 `saveToken()` 的完整调用链是：
  /// ```
  /// r0 = DateTime::_getCurrentMicros()      // 当前微秒
  /// x2 = r0 / 1000                          // -> 当前毫秒 currentMillis
  /// if (remember) x2 = currentMillis + 1296000000   // 字面量 0x4d3f6400
  /// SharedPreferences.setString("tokenExpireTime", x2.toString())
  /// ```
  /// 并且 `init()` 侧的比较逻辑同样是毫秒级的
  /// （`currentMillis = _getCurrentMicros() / 1000`，再和
  /// `int.parse(tokenExpireTime)` 比较），两边单位一致，确认
  /// **1296000000 的单位是毫秒**：1,296,000,000 ms = 1,296,000 s = 15 天，
  /// **不是** 30 天（30 天应为 2,592,000,000 ms）。这是从反汇编常量和
  /// 两处一致的毫秒级运算直接算出来的，不是靠猜测；和委托任务描述里
  /// 提到的"30 天"线索不一致，这里以反汇编实际计算为准，已在任务汇报
  /// 里注明这个出入。
  static const int tokenValidDurationMs = 1296000000;

  /// App 启动时调用：读取本地持久化的 token / 过期时间 / 通知开关。
  ///
  /// 对应反汇编里的异步 `init()`：先 `SharedPreferences.getInstance()`，
  /// 再读 token / tokenExpireTime，若未过期则恢复 token，最后读通知开关
  /// （默认 true）。
  ///
  /// **1.0.12+13 新增且需要特别注意的一点**：`init()` 末尾反汇编里确实多了
  /// 一条 `bl Global::getFriends` 调用，但紧接着就是
  /// `_completeWithNoFutureOnAsyncReturn`（也就是 `init()` 自己 return 了），
  /// **中间没有 `_awaitHelper()`**——也就是说 `init()` 并没有 `await`
  /// `getFriends()`，是"调用后不等待就返回"（fire-and-forget）。这里原样
  /// 还原这个真实行为：调用 [getFriends] 但不加 `await`，不要"顺手"替它
  /// 补上 await（那是编造，不是反汇编里的真实控制流）。
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final String? savedToken = _prefs?.getString(_kTokenKey);
    final String? expireTimeStr = _prefs?.getString(_kTokenExpireTimeKey);
    // 对应反汇编 async_op 里的分支：先取当前毫秒时间戳，savedToken /
    // expireTimeStr 任一为 null 都直接跳过恢复（不还原 token）；
    // 都不为 null 时 parse expireTimeStr 并和 currentMillis 比较，
    // `parsed <= currentMillis` 判定为过期（b.le 跳过恢复），
    // 否则才把 token 恢复成 savedToken。
    final int nowMillis = DateTime.now().millisecondsSinceEpoch;
    if (savedToken != null && expireTimeStr != null) {
      final int? expireMillis = int.tryParse(expireTimeStr);
      if (expireMillis != null && expireMillis > nowMillis) {
        token = savedToken;
      }
    }
    notification = _prefs?.getBool(_kNotificationKey) ?? true;
    // 不加 await：和反汇编的真实控制流一致，见上方方法注释。
    // ignore: unawaited_futures
    getFriends();
  }

  /// 拉取通讯录（好友/群聊/机器人），按 `chat_type` 分组后分别填进
  /// [friends]/[groups]/[bots] 和对应的 Map。
  ///
  /// 这是 1.0.12+13 版反汇编里新增的方法，完整调用链是：
  /// 1. `NetDio().addressBookListApi()`（await）；
  /// 2. 取其 `AddressBookResponse.list`（`List<AddressBookItem>`，每个
  ///    `AddressBookItem` 自带一个 `chatType` 和自己的 `list`
  ///    （`List<AddressBookInfo>`）——注意这是"外层按组、组内再有一份列表"
  ///    的结构，不是一个拍平的大列表，字段名已经用 `lib/proto/friend.pb.dart`
  ///    核对过，和 full.proto 第 740 行附近的 `AddressBookItem`/
  ///    `AddressBookResponse` 定义完全一致）；
  /// 3. 对 `response.list` 里的每个 `AddressBookItem`，按
  ///    `item.chatType` 三选一分支（反汇编里的比较顺序就是下面 switch 的
  ///    顺序：先测 P2P，再测 BOT，最后测 GROUP，不是按 ChatType 的数值
  ///    1/2/3 顺序，原样保留，不替作者"整理"成数值顺序）：
  ///    - `ChatType.CT_P2P` → `item.list` 整体赋给 [friends]，并对其中
  ///      每个 `AddressBookInfo` 执行 `friendsMap[info.id] = info`；
  ///    - `ChatType.CT_BOT` → 同理赋给 [bots] / [botsMap]；
  ///    - `ChatType.CT_GROUP` → 同理赋给 [groups] / [groupsMap]；
  ///    - 其它取值（比如 `CT_UNKNOWN`）：反汇编里没有对应分支，直接跳过
  ///      不处理。
  static Future<void> getFriends() async {
    final AddressBookResponse response = await NetDio().addressBookListApi();
    for (final AddressBookItem item in response.list) {
      switch (item.chatType) {
        case ChatType.CT_P2P:
          friends = item.list;
          friendsMap = <String, AddressBookInfo>{
            for (final AddressBookInfo info in item.list) info.id: info,
          };
          break;
        case ChatType.CT_BOT:
          bots = item.list;
          botsMap = <String, AddressBookInfo>{
            for (final AddressBookInfo info in item.list) info.id: info,
          };
          break;
        case ChatType.CT_GROUP:
          groups = item.list;
          groupsMap = <String, AddressBookInfo>{
            for (final AddressBookInfo info in item.list) info.id: info,
          };
          break;
        default:
          // 反汇编里没有对应分支，原样跳过。
          break;
      }
    }
    for (final AddressBookInfo info in <AddressBookInfo>[
      ...friends,
      ...groups,
      ...bots,
    ]) {
      setAvatarUrl(info.id, info.avatarUrl);
    }
  }

  /// 保存 token。
  ///
  /// 对应反汇编 `saveToken(dynamic, dynamic)`：
  /// 1. 无条件把 token 存进内存静态字段 + SharedPreferences 的 "token" 键；
  /// 2. 无条件计算 `currentMillis`，**仅当** 第二个参数（[remember]）为
  ///    true 时才在 currentMillis 上加 [tokenValidDurationMs]；
  /// 3. 不管 remember 是 true 还是 false，都会把算出来的毫秒值
  ///    `toString()` 后写进 "tokenExpireTime" 键（false 时相当于写入
  ///    "刚好是当前时间"的过期时间，等效于让 token 立刻视为过期）。
  /// 之前的实现里漏掉了"remember=false 时也要写 tokenExpireTime"这一步，
  /// 这里已按真实控制流修正。
  static Future<void> saveToken(String token, {bool remember = true}) async {
    Global.token = token;
    await _prefs?.setString(_kTokenKey, token);
    final int nowMillis = DateTime.now().millisecondsSinceEpoch;
    final int expireMillis =
        remember ? nowMillis + tokenValidDurationMs : nowMillis;
    await _prefs?.setString(_kTokenExpireTimeKey, expireMillis.toString());
  }

  /// 保存并持久化通知开关。
  static Future<void> saveNotification(bool value) async {
    notification = value;
    await _prefs?.setBool(_kNotificationKey, value);
  }

  /// 清空本地持久化数据（SharedPreferences.clear()）。
  static Future<void> clearProfile() async {
    await _prefs?.clear();
  }

  /// 退出登录：先清空持久化数据，再重置内存中的 token / userInfo。
  static Future<void> logout() async {
    await clearProfile();
    token = '';
    userInfo = User();
  }
}
