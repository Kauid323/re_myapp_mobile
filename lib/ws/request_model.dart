import 'package:myapp_mobile/proto/websocket.pb.dart';

/// 单次 WS 请求的轻量包装模型。
///
/// 对应反汇编 `ws/request_model.dart` 中的 `class Request`（class id 524,
/// size 0x14：3 个字段）。这个类本身的 `toJson()` 方法体在反汇编里是完整的：
/// ```
/// Map<String, dynamic> toJson(Request r) => {
///   'seq': r.field_7,
///   'cmd': r.field_b,
///   'data': r.field_f,
/// };
/// ```
/// 字段写入顺序 `seq -> cmd -> data` 就是上面这三行的顺序。
///
/// **seq 的真实类型/来源**：在 `lib/utils/websocket.dart` 的
/// `WebsocketUtils.sendMessage(cmd, data)` 里可以看到构造 `Request` 之前
/// 先调用了 `Utils.getUUID()`，取其结果填进 `field_7`（也就是 `seq`）。
/// 也就是说 `seq` 实际上是一个 UUID 字符串（请求/追踪 ID），**不是**自增
/// 整数——这是我们在第一版实现里猜错的地方，这里已按真实调用链更正。
class Request {
  Request({required this.seq, required this.cmd, this.data});

  /// 请求标识，真实取值是 [Utils.getUUID]（见上面说明），字符串类型。
  final String seq;

  /// 操作类型（cmd 字符串），例如 login / heartbeat / push_message /
  /// invite_apply / agree_invite_apply 等（具体取值见
  /// `lib/utils/websocket.dart` 里的 `WsCmd`）。
  final String cmd;

  /// 附带的数据，例如登录帧的用户信息；心跳帧是空 Map（`{}`），不是 null
  /// ——这一点在 `websocket2.dart::sendHeartbeat` 的反汇编里能看到明确调用
  /// 了 `Map._fromLiteral([])` 构造一个空 Map 再传给 sendMessage，而不是
  /// 直接传 null。
  final Map<String, dynamic>? data;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'seq': seq,
        'cmd': cmd,
        'data': data,
      };

  /// 转成 proto 的 [WSHeader]（只有 cmd 字段），供需要发送 protobuf 二进制帧
  /// 的场景使用。reqId 留空，暂未发现业务上强制要求填充的证据。
  WSHeader toHeader() => WSHeader()..cmd = cmd;
}

// ---------------------------------------------------------------------------
// 下面两个帮助类（LoginFrameData / HeartbeatFrameData）不是反汇编里直接存在
// 的类——反汇编中 `sendLogin()` / `sendHeartbeat()` 都是直接手写 Map 字面量
// 传给 `WebsocketUtils.sendMessage(cmd, data)`，并没有专门的 Request 子类。
// 这里只是把"登录帧 data 字段长什么样"、"心跳帧 data 字段长什么样"这两个
// 已经从反汇编里证实的 Map 结构包了一层轻量帮助类，方便调用方构造，属于
// CONTRACT.md 允许的"按调用方传入的参数名称/类型合理推断"范畴，不是凭空
// 发明的业务逻辑。
// ---------------------------------------------------------------------------

/// 登录帧的 `data` 字段结构。
///
/// 字段名取自反汇编 `websocket2.dart::sendLogin` 里能直接看到的字符串字面量：
/// "userId" / "token" / "platform" / "deviceId"。对应的真实取值来源：
/// - userId: `Global.userInfo.userId`（proto User 的 user_id 字段）
/// - token: `Global.token`
/// - platform: `Platform.operatingSystem`（dart:io，原样字符串，不是
///   简化过的 "android"/"ios" 常量）
/// - deviceId: `await PlatformDeviceId.getDeviceId()`，为 null 时保持
///   null，不为 null 时会先 `.trim()` 再放进去
class LoginFrameData {
  LoginFrameData({
    required this.userId,
    required this.token,
    required this.platform,
    required this.deviceId,
  });

  final String userId;
  final String token;
  final String platform;
  final String? deviceId;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'userId': userId,
        'token': token,
        'platform': platform,
        'deviceId': deviceId,
      };
}
