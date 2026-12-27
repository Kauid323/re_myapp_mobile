# 重建工程统一约定（CONTRACT）

> 本文件供各个子任务（子代理）在重建 `myapp_mobile_rebuilt` 工程的 Dart 代码时共同遵守，
> 保证互相 import 时类名、包名、函数签名一致，不出现编译期找不到符号的问题。

## 0. 大前提（必须遵守）

1. **只能看 proto 文件**：`/storage/emulated/0/Download/dsh/yhchat/yhchatAPI-main/src/full.proto`
   是唯一允许参考的协议文档来源；Dart 侧的 `proto/*.pb.dart` 字段/消息定义要以这个文件为准。
2. **反汇编目录只读参考，禁止照抄语法**：
   `/storage/emulated/0/Download/dsh/yhchat/fby/asm/myapp_mobile/` 下的 `.dart` 文件是 Dart AOT
   反汇编文本（含 `// 0x...`、`EnterFrame`、`bl ...` 等汇编注释，以及 `class :: {}` 这类不是合法
   Dart 的占位类）。只能从里面提取：类名、字段名、方法名、调用的 API/字符串常量、大致的调用关系、
   UI 大致结构（Scaffold/AppBar/ListView 等 widget 调用）。**禁止把反汇编注释、asm 片段原样抄进新
   代码**；输出必须是合法可编译的 Dart。
3. **禁止读取/查看任何二进制内容**（包括 `libapp.so`、APK 内的图片/字体等二进制资源）。需要用到
   图片等资源时，只建立资源目录结构和 `pubspec.yaml` 声明，图片文件本身留空由用户自行从原 APK
   拷贝，不要尝试用代码解包二进制取出图片字节。
4. **反汇编中大量类只有空壳**（例如 `MessageItem`、`ContactGroup` 的方法体在反汇编里几乎是空的）。
   遇到这种情况，按照：
   - proto 消息字段（如果这个类对应某个 proto message）
   - 反汇编里能看到的字段访问 / getter / setter 名称
   - 调用方传入的参数名称和类型
   尽量合理推断出字段和方法，写出**语义合理、可编译**的实现；对于完全无法确定的业务细节（例如某个
   按钮点击后的具体业务规则），在代码里用 `// TODO(rebuild): 反汇编中为空壳，未能还原原始逻辑，这里
   是基于 XXX 做的最小可用实现` 标注清楚，不要编造成"已确认"的原始行为。
5. 最终交付时要如实说明：这是"基于协议和反汇编痕迹重建的可编译工程"，不是对原 APK 的逐字节还原。

## 1. 工程基本信息

- 新工程根目录：`/storage/emulated/0/Download/dsh/yhchat/fby/myapp_mobile_rebuilt/`
- Dart package 名：`myapp_mobile`（与原工程一致，import 用 `package:myapp_mobile/...`）
- `pubspec.yaml` 已经写好，依赖已声明（dio、protobuf、flutter_riverpod、riverpod、state_notifier、
  provider、shared_preferences、sqflite、path_provider、device_info_plus、package_info_plus、
  platform_device_id、uuid、bot_toast、cached_network_image、flutter_svg、photo_view、
  flutter_highlighter、highlighter、w_popup_menu、file_picker、image_picker、
  flutter_local_notifications、web_socket_channel、url_launcher、event_bus、rxdart、xml、
  petitparser、qiniu_sdk_base、qiniu_flutter_sdk、fixnum、cupertino_icons）。
  如果你的模块确实需要新增依赖，直接在 `pubspec.yaml` 里追加，并在你的任务汇报里说明新增了什么、
  为什么。**不要删除别人已经加的依赖。**
- `fengtwemoji` 包目前**没有**加入依赖（pub.dev 找不到同名公开包，疑似私有表情资源包）。涉及到表情
  面板的代码，先用一个本地占位 Widget（比如显示普通 emoji 文本或者留空的 `SizedBox`）代替，并打
  `// TODO(rebuild): fengtwemoji 包缺失` 注释，不要因为缺这个包导致整个文件编译不过。

## 2. 网络 / 协议基本信息（来自反汇编 `net/apis.dart`）

- REST Base URL: `https://chat-go.jwzhd.com/`
- WebSocket URL: `wss://chat-ws-go.jwzhd.com/ws`
- 请求头：`token`（登录态 token）、`accept`
- 两种 content-type：
  - `application/json`：大多数 REST 接口
  - `application/x-protobuf`：protobuf 接口（dio 实例叫 `dioProto`）
- 已知 REST 路径见反汇编，前缀统一是 `v1/`，例如：
  `v1/user/email-login`、`v1/user/get-user`、`v1/msg/send-message`、`v1/msg/list-message`、
  `v1/conversation/list`、`v1/group/create-group`、`v1/bot/create-bot`、
  `v1/friend/address-book-list` 等（完整列表以 `net/apis.dart` 反汇编文本为准，自己读取该文件获取
  全部路径字符串）。

## 3. proto 文件组织（对应 `lib/proto/`）

严格按 `full.proto` 里的顺序和分组拆成以下文件（和原反汇编目录结构保持一致），每个文件用
`package:protobuf` 的 `GeneratedMessage` / `PbEnum` 手写等价实现（因为本环境不能跑 `protoc`）：

- `lib/proto/google/protobuf/any.pb.dart`：`Any` 消息（标准 protobuf，字段 `type_url` / `value`）。
- `lib/proto/common/common.pb.dart` + `lib/proto/common/common.pbenum.dart`：
  所有枚举（`ChatType`、`UserRelation`、`BotType`、`ContentType`、`CodeStatus`、
  `BotBoardContentType`、`SenderType`）放 `.pbenum.dart`；
  公共消息（`ResponseHeader`、`RequestHeader`、`RequestPagination`、`Medal`、`UserRemarks`、
  `UserAttr`、`ThinResponse`、`Content`、`TagGroup`、`BotBoardMessage`、`Bot`、`Group`、`Sender`、
  `Instruction1`）放 `.pb.dart`。
- `lib/proto/user.pb.dart`：`UserInfoResponse`、`User`、`UserGetRequest`、`UserGetResponse`、
  `User2`、`GetSelfMedal`、`UserEditRequest`、`UserEditResponse`、`ClientsResponse`、
  `ClientsInfo`、`UserInfoResponse` 等 User 相关（第 330~430 行附近，自己读 proto 确认范围）。
- `lib/proto/message.pb.dart`：`MsgSendRequest`、`MediaInfo`、`MsgSendResponse`、
  `MsgListBySeqRequest/Response`、`MsgListResponseMsgItem`、`FileDownloadRecord`、
  `MsgListRequest/Response`、`ButtonReportRequest`、`RecallMsg`、`PicListMsgByMidSeqRequest`。
- `lib/proto/bot.pb.dart`：`BotInfoRequest/Response`、`BoardRequest/Response`、
  `CreateBotRequest/Response`、`ListFollowerRequest/Response`、`GetBotInstructionRequest/Response`、
  `GroupBotResponse` 等 Bot 相关。
- `lib/proto/conversation.pb.dart`：`JoinGroupListRequest/Response`、
  `ConversationListRequest/Response`、`ConversationListResponseConversationItem`、`AtRecord`。
- `lib/proto/friend.pb.dart`：`AddressBookRequest/Response`、`AddressBookItem`、`AddressBookInfo`、
  `FriendRequestListRequest/Response`、`FriendRequestItem`、`TagMemberRequest`、
  `InfoAddFriendRequest/Response`。
- `lib/proto/group.pb.dart`：`GroupInfoRequest/Response`、`GroupMemberListRequest/Response`、
  `GroupMember`、`User1`、`GroupEditRequest`、`BotListRequest`、`CreateGroupRequest/Response`、
  `DismissGroupRequest`。
- `lib/proto/instruction.pb.dart`：`Instruction`、`Menu`。
- `lib/proto/websocket.pb.dart`：`WSHeader`、`WSMessage`、`HeartbeatAckResponse`、`MsgInput`、
  `PushMessage`、`InviteApplyResponse`、`StreamMessage`、`LiveMessage`、`FileSend`、
  `RiskWarningMessage`、`LiveInviteMessage`、`CommonMessage`、`UpdateChatName`、`UpdateChatAvatar`。

类名、字段名、字段 Dart 类型严格对应 proto 的 message/字段名（转成 Dart 命名习惯时，字段用
lowerCamelCase，消息名保持 PascalCase，和 proto 原名一一对应，不要自己改名，否则其它模块 import
会对不上）。`int64` 在 Dart protobuf 里用 `Int64`（来自 `package:fixnum`）。

> **已落地的嵌套消息命名**（`lib/proto/` 已完成，以下是实际采用的类名，其它模块引用时按这个来）：
> proto 里有几个消息内部又嵌套定义了同名/同结构的子消息（`Data`、`User`、`Group`），Dart 没有
> 嵌套 class 的真正支持，统一按 `外层名_内层名` 命名：
> `ListFollowerRequest_Data`、`JoinGroupListRequest_Data`、`TagMemberRequest_Data`、
> `GetBotInstructionResponse_Data`、`ListFollowerResponse_User`（区别于顶层 `User`）、
> `JoinGroupListResponse_Group`（区别于顶层 `Group`）。

## 4. 核心基础设施命名（对应 `lib/common/`、`lib/utils/`、`lib/models/`、`lib/ws/`）

- `lib/common/global.dart`：`abstract class Global`，静态字段 `token`（String）、
  `userInfo`（`User`，来自 `lib/proto/user.pb.dart`）、`eventBus`（`EventBus`）、
  `notification`（bool）、`appLifecycleState`，方法 `init()`、`saveToken(String token, {bool
  remember})`、`saveNotification(bool v)`、`clearProfile()`、`logout()`。
- `lib/common/constants_colors.dart`：`class ChatColors`，`static const primaryColor =
  Color(0xFF9074F4);`（**更正**：曾写成 `0xFF90F474`，是把反汇编注释里的字节顺序看反了；
  `infra-rebuild` 按机器码 `mov x1,#0x74f4; movk x1,#0xff90,lsl #16` 精确反推得到
  `0xFF9074F4`，与十进制常量 4287657204 完全对得上，以这个为准）等。
- `lib/common/localNotification.dart`：`class LocalNotificationManager`，封装
  `flutter_local_notifications`。
- `lib/common/widget.dart`：公共小组件（avatar、loading 等）。
- `lib/utils/utils.dart`：`class Utils`，静态方法 `getUUID()`、`timestampToHrMin()`、
  `millisecondsTimestampToHrMin()`、`getCurrentMsTimestampInt64()`、`getZeroInt64()`、
  `isToday()`、`isToyear()`、`isPhoneNumber()`、`isEmailNumber()`、`getAvatarWithDefalut()`、
  `uint8List2Stream()`。
- `lib/utils/websocket.dart`：`class WebsocketUtils`，封装 `web_socket_channel` 连接/重连/心跳。
- `lib/utils/qiniu.dart`：`class Qiniu`，封装七牛上传。
- `lib/models/message.dart`：`class MessageItem`，聊天消息的 UI 层模型（由
  `proto/message.pb.dart` 的 `MsgListResponseMsgItem` 映射而来，附加 UI 用的状态字段，如发送中/
  失败/已读）。
- `lib/ws/request_model.dart`：WebSocket 请求的轻量模型（登录帧、心跳帧等），内部用
  `proto/websocket.pb.dart` 的类型。

## 5. 网络层（`lib/net/apis.dart`）

- `class NetDio`：单例，持有两个 `Dio` 实例 `dio`（json）和 `dioProto`（protobuf），拦截器里统一加
  `token` 请求头。所有接口方法名与反汇编里出现的方法名保持一致（`emailLoginApi`、
  `getConvertionList`、`sendMessage`、`getMsgList` 等），返回类型用 `lib/proto/*.pb.dart` 里对应
  的 Response 类，或在还未确定具体 proto 类型时先返回 `Map<String, dynamic>` / `Response` 并打
  TODO。

## 6. 状态管理（`lib/provider/`）

同时用到 `flutter_riverpod`（`StateNotifier`）和旧版 `provider`（`ChangeNotifier`），与反汇编里
`ConversationListNotifier`、`MessageListNotifier`、`HomeNotifier` 对应：
- `lib/provider/conversation_list.dart`：`class ConversationListNotifier extends
  StateNotifier<List<...>>`，配套 `final conversationListProvider = StateNotifierProvider<...>(...)`。
- `lib/provider/message_list_notifier.dart`：同理，管理当前会话的消息列表。
- `lib/provider/home_notifier.dart`：首页 Tab/未读数等全局状态，用 `ChangeNotifier`。

## 7. 页面（`lib/pages/`）

目录结构与原反汇编一致：`pages/login.dart`、`pages/my_home.dart`、`pages/check_version.dart`、
`pages/recommend/recommend.dart`、`pages/contacts/*`、`pages/dashboard/*`、`pages/home/*`
（含 `pages/home/message_list/*`）。每个页面是 `StatefulWidget`/`ConsumerStatefulWidget`，UI 用
标准 Material 组件搭出能跑的骨架 + 已知数据绑定，暂时无法还原的交互用 TODO 注释标出。

## 8. main.dart

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Global.init();
  runApp(const MyApp());
}
```
`MyApp` 用 `ProviderScope`（riverpod）包裹 `MaterialApp`，
`navigatorObservers: [BotToastNavigatorObserver()]`、`builder: BotToastInit()`、
`theme: ThemeData(primarySwatch: ..., appBarTheme: ...)`，入口页面是登录检查/首页。

## 9. 完成后的自检

每个子任务写完后：
1. 自己过一遍文件，确认没有残留反汇编注释、没有 `class :: {}` 这种非法语法。
2. 确认用到的 import 路径都是 `package:myapp_mobile/...` 或 pub 包，没有 import 不存在的文件。
3. 如果中途做了命名/签名上和本文件不一致的选择，必须在任务结果里明确说明"改了什么、为什么"，
   方便后续模块跟进调整。
