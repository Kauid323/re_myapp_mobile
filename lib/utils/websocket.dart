import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:platform_device_id/platform_device_id.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/proto/websocket.pb.dart';
import 'package:myapp_mobile/utils/utils.dart';
import 'package:myapp_mobile/ws/request_model.dart';

/// WebSocket 命令（cmd）字符串常量。
///
/// login / heartbeat / push_message / invite_apply / agree_invite_apply
/// 都是反汇编 `websocket2.dart` 里直接出现的字符串字面量（可以在
/// `onMessage()` / `sendLogin()` / `sendHeartbeat()` 的调用链里逐一看到）。
class WsCmd {
  WsCmd._();

  static const String login = 'login';
  static const String heartbeat = 'heartbeat';
  static const String pushMessage = 'push_message';
  static const String inviteApply = 'invite_apply';
  static const String agreeInviteApply = 'agree_invite_apply';
}

/// 封装云湖 WebSocket 长连接。
///
/// 这是把反汇编里**两份**相关文件合并后的结果：
/// - `utils/websocket.dart`（`class WebsocketUtils`，单例，负责连接本身：
///   openConnect / _openConnectByAddr / sendMessage / webSocketOnMessage /
///   onDone / onError / reconnect / close）；
/// - `websocket2.dart`（`class Websocket2`，在 `WebsocketUtils` 之上包了
///   一层业务逻辑：onMessage 按 cmd 分发、onAfterConnect 发登录帧、
///   startHeartbeat/destroyHeartBeat 心跳、sendLogin/sendHeartbeat、
///   stopWebsocket）。
///
/// 下面每个方法的注释里都写了对应反汇编方法名和已确认的调用链，供后续核对。
class WebsocketUtils {
  WebsocketUtils._internal();

  static final WebsocketUtils _instance = WebsocketUtils._internal();

  /// 单例工厂构造，对应反汇编里的 `static WebsocketUtils _instance()`。
  factory WebsocketUtils() => _instance;

  /// 配置接口拿不到地址时的兜底地址（CONTRACT.md 第 2 节给出的常量）。
  static const String _fallbackWsUrl = 'wss://chat-ws-go.jwzhd.com/ws';

  // reconnect() 延迟。依据：objs.txt Obj!Duration@8aea61 { off_8: 0x4c4b40 } = 5s。
  static const Duration _reconnectDelay = Duration(seconds: 5);

  // 心跳间隔。依据：objs.txt Obj!Duration@8aea71 { off_8: 0x1c9c380 } = 30s。
  static const Duration _heartbeatInterval = Duration(seconds: 30);

  IOWebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;

  void Function(dynamic raw)? _onMessage;
  void Function()? _onConnected;

  /// 收到的全量 WS 原始帧广播流，页面层如果想自己订阅原始数据可以用这个；
  /// 业务层面更常见的分发方式是走 [Global.eventBus]（见 [_handleRawMessage]）。
  final StreamController<dynamic> _rawController =
      StreamController<dynamic>.broadcast();

  Stream<dynamic> get rawMessageStream => _rawController.stream;

  // ---------------------------------------------------------------------
  // 连接层：对应反汇编 `utils/websocket.dart::WebsocketUtils`
  // ---------------------------------------------------------------------

  /// 初始化连接：[onMessage] 对应反汇编里 `initWebsocket` 存进 field_b 的
  /// 回调，收到任何帧都会原样转发给它；[onConnected] 对应存进 field_f 的
  /// 回调，在 `_openConnectByAddr` 成功建立/判定为已连接后会被调用一次
  /// （反汇编里是一次不解析具体签名的动态调用，这里显式声明成
  /// `void Function()`）。
  void initWebsocket({
    void Function(dynamic raw)? onMessage,
    void Function()? onConnected,
  }) {
    // 反汇编里原样 print 的调试字符串。
    // ignore: avoid_print
    print('initWebsocket');
    _onMessage = onMessage;
    _onConnected = onConnected;
    openConnect();
  }

  /// 对应反汇编 `openConnect()`：先打 `NetDio().getUrlConfigureApi()`，
  /// 成功时在其 `.then()` 回调里解析出地址再 `_openConnectByAddr(addr)`，
  /// 失败时用 `.catchError()` 兜底。
  ///
  /// 解析逻辑按反汇编还原：`JsonCodec.decode(response)`，要求 `code == 2`
  /// 且 `data["websocketUrl"]` 是非空字符串，否则用 [_fallbackWsUrl]；
  /// 请求失败也连 [_fallbackWsUrl]。
  void openConnect() {
    NetDio().getUrlConfigureApi().then((String response) {
      String url = _fallbackWsUrl;
      try {
        final dynamic decoded = jsonDecode(response);
        if (decoded is Map && decoded['code'] == 2) {
          final dynamic data = decoded['data'];
          if (data is Map) {
            final dynamic ws = data['websocketUrl'];
            if (ws is String && ws.isNotEmpty) {
              url = ws;
            }
          }
        }
      } catch (_) {
        // 解析失败，使用兜底地址。
      }
      _openConnectByAddr(url);
    }).catchError((Object error) {
      _openConnectByAddr(_fallbackWsUrl);
    });
  }

  /// 对应反汇编 `_openConnectByAddr(addr)`。
  ///
  /// 反汇编里这个方法开头会先打一行调试日志（旧 channel 的
  /// `identityHashCode` + `readyState`），然后有一个"如果旧 channel 看起来
  /// 还可用（readyState 是 2，或者判定条件里提到的另一种状态）就跳过重连，
  /// 只打印"由于readyState，跳过"，直接走到末尾调用 onConnected 回调"的分支；
  /// 否则才真的 `IOWebSocketChannel.connect()` + `.stream.listen(...)`，
  /// 监听结束后同样调用 onConnected 回调。
  ///
  /// TODO(rebuild): 判断"旧 channel 是否还可用"的具体布尔表达式在反汇编里
  /// 经过了好几层取反/位运算，没能 100% 摊平还原，这里用一个语义等价但
  /// 更直白的写法：**只要当前已经有一个未关闭的 channel，就不重复连接**。
  void _openConnectByAddr(String addr) {
    _reconnectTimer?.cancel();
    final IOWebSocketChannel? old = _channel;
    if (old != null && old.closeCode == null) {
      // ignore: avoid_print
      print('由于readyState，跳过');
      _onConnected?.call();
      return;
    }
    _subscription?.cancel();
    _channel = IOWebSocketChannel.connect(
      Uri.parse(addr),
      // Dart 自带的 ping/pong：长时间收不到 pong 会关闭连接并触发 onDone，
      // 让心跳/断线重连能发现已经失效的 TCP 连接（尤其从后台切回来时）。
      pingInterval: const Duration(seconds: 20),
    );
    _subscription = _channel!.stream.listen(
      webSocketOnMessage,
      onDone: onDone,
      onError: onError,
    );
    _onConnected?.call();
  }

  /// 对应反汇编 `webSocketOnMessage(raw)`：有回调就转发，没有就什么都不做。
  void webSocketOnMessage(dynamic raw) {
    _rawController.add(raw);
    _onMessage?.call(raw);
  }

  /// 对应反汇编 `onDone`：打印断开日志（channel 的 closeCode /
  /// closeReason），然后 `reconnect()`。
  void onDone() {
    final int? closeCode = _channel?.closeCode;
    final String? closeReason = _channel?.closeReason;
    // ignore: avoid_print
    print(
      '${identityHashCode(this)}, websocket断开了, closeCode: $closeCode, '
      'closeReason: $closeReason',
    );
    reconnect();
  }

  /// 对应反汇编 `onError(error)`：打日志。反汇编里没有 onError -> reconnect
  /// 的调用，但连接出错时通常也不会再触发 onDone，这里补上重连保证能恢复。
  void onError(Object error) {
    // ignore: avoid_print
    print('error------------>$error');
    // 连接已经不可用，交给 reconnect 统一处理（重复调度会被定时器去重）。
    reconnect();
  }

  /// 对应反汇编 `reconnect()`：延迟 5 秒后打印 "websocket reconnect"，再
  /// `openConnect()` 重新拉取配置地址建立连接。同一时间只保留一个重连定时器。
  void reconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(_reconnectDelay, () {
      // ignore: avoid_print
      print('websocket reconnect');
      _channel = null;
      openConnect();
    });
  }

  /// 对应反汇编 `sendMessage(cmd, data)`：
  /// 1. `Utils.getUUID()` 生成 seq；
  /// 2. 构造 [Request] 并 `jsonEncode`；
  /// 3. 如果当前 channel 的 `closeCode` 不为空（已经断开），先触发
  ///    [reconnect]；
  /// 4. 不管上一步如何，只要 channel 还在就往 sink 里 `add()` 这条
  ///    JSON 文本帧。
  void sendMessage(String cmd, Map<String, dynamic>? data) {
    final Request request =
        Request(seq: Utils.getUUID(), cmd: cmd, data: data);
    final String payload = jsonEncode(request.toJson());
    final IOWebSocketChannel? channel = _channel;
    if (channel != null && channel.closeCode != null) {
      reconnect();
    }
    try {
      channel?.sink.add(payload);
    } catch (_) {
      // 连接已关闭时 sink.add 可能抛异常，交给重连恢复。
      reconnect();
    }
  }

  /// 对应反汇编 `close()`：关闭当前 channel 的 sink。
  void close() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _subscription?.cancel();
    _subscription = null;
    try {
      _channel?.sink.close();
    } catch (_) {}
    _channel = null;
  }

  // ---------------------------------------------------------------------
  // 业务层：对应反汇编 `websocket2.dart::Websocket2`
  //
  // 原始反汇编里 Websocket2 是一个独立的单例类，持有一个 WebsocketUtils
  // 实例并通过它连接；这里按 CONTRACT.md 的文件划分（只产出一个
  // `utils/websocket.dart`）把 Websocket2 的业务逻辑合并进同一个类里，
  // 对外只暴露 [connect] / [disconnect] 两个入口。
  // ---------------------------------------------------------------------

  /// 建立连接：注册消息回调 + 连接成功回调（登录 + 心跳），然后开始连接。
  void connect() {
    initWebsocket(
      onMessage: _handleRawMessage,
      onConnected: _onAfterConnect,
    );
    // 反汇编 `Websocket2::initWebsocket()` 在初始化连接后立刻启动心跳，
    // 不等连接成功回调。
    _startHeartbeat();
  }

  /// 对应反汇编 `Websocket2::onAfterConnect()`：只发登录帧（心跳在
  /// `initWebsocket` 里已经启动）。
  void _onAfterConnect() {
    _sendLogin();
  }

  /// 对应反汇编 `Websocket2::sendLogin()`。
  ///
  /// 字段来源都是从调用链里直接确认的：
  /// - `platform`: `Platform.operatingSystem`（dart:io，原始系统名字符串，
  ///   不是简化过的 "android"/"ios" 常量）；
  /// - `deviceId`: `await PlatformDeviceId.getDeviceId()`，非空时会先
  ///   `.trim()`；
  /// - `userId`: `Global.userInfo.userId`（proto User 的 user_id 字段）；
  /// - `token`: `Global.token`。
  /// cmd 固定是反汇编里的字符串字面量 "login"。
  Future<void> _sendLogin() async {
    final String platform = Platform.operatingSystem;
    String? deviceId;
    try {
      deviceId = await PlatformDeviceId.getDeviceId;
    } catch (_) {
      // TODO(rebuild): 反汇编里对 getDeviceId() 失败的处理方式未能确认。
      deviceId = null;
    }
    final LoginFrameData loginData = LoginFrameData(
      userId: Global.userInfo.userId,
      token: Global.token,
      platform: platform,
      deviceId: deviceId?.trim(),
    );
    sendMessage(WsCmd.login, loginData.toMap());
  }

  /// 对应反汇编 `Websocket2::startHeartbeat()`：周期性发送心跳帧。
  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(_heartbeatInterval, (_) {
      _sendHeartbeat();
    });
  }

  /// 对应反汇编 `Websocket2::destroyHeartBeat()`。
  void _destroyHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// 对应反汇编 `Websocket2::sendHeartbeat()`：cmd 固定为 "heartbeat"，
  /// data 是一个**空 Map**（反汇编里明确调用了 `Map._fromLiteral([])`，
  /// 不是传 null）。
  void _sendHeartbeat() {
    sendMessage(WsCmd.heartbeat, <String, dynamic>{});
  }

  /// 对应反汇编 `Websocket2::onMessage(raw)`：把收到的原始帧转换成
  /// [WSMessage]，按 `header.cmd` 分发：
  /// - `push_message`：直接把整个 [WSMessage] 通过 [Global.eventBus] 广播
  ///   出去（反汇编里**没有**对 `data` 做 `Any.unpack`，就是原样 fire 整个
  ///   WSMessage，页面层自己按需要从 `message.data` 里解包）。
  /// - `invite_apply` / `agree_invite_apply`：广播一个 [TransEvent]
  ///   `(cmd, '')`（字段来源见 `common/global.dart` 里 [TransEvent] 的注释）。
  /// - 其它 cmd：反汇编里没有对应分支，不处理。
  void _handleRawMessage(dynamic raw) {
    // 反汇编 `Websocket2::onMessage` 一进来就先 print 了这句调试字符串
    // （是反汇编里真实存在的字符串字面量，不是汇编注释，按 CONTRACT 允许
    // 的"提取字符串常量"保留下来，方便和原始行为对照；这是作者自己写的
    // 调试日志，不影响业务逻辑）。
    // ignore: avoid_print
    print('收到消息啦啦啦啦🌶');
    if (raw is! List<int>) {
      return;
    }
    WSMessage message;
    try {
      message = WSMessage.fromBuffer(raw);
    } catch (_) {
      // TODO(rebuild): 反汇编里这一步前有一个 `List<int>` 的类型校验，
      // 校验失败时的具体行为没能确认，这里直接丢弃这一帧。
      return;
    }
    final String cmd = message.header.cmd;
    switch (cmd) {
      case WsCmd.pushMessage:
        Global.eventBus.fire(message);
        break;
      case WsCmd.inviteApply:
        Global.eventBus.fire(const TransEvent(WsCmd.inviteApply, ''));
        break;
      case WsCmd.agreeInviteApply:
        Global.eventBus.fire(const TransEvent(WsCmd.agreeInviteApply, ''));
        break;
      default:
        break;
    }
  }

  /// 对应反汇编 `Websocket2::stopWebsocket()`：先停心跳，再关闭连接。
  void disconnect() {
    _destroyHeartbeat();
    close();
  }

  /// App 回到前台时调用：连接已断开或尚未建立就立即重连，否则发一次心跳。
  void ensureConnected() {
    final IOWebSocketChannel? channel = _channel;
    if (channel == null || channel.closeCode != null) {
      _channel = null;
      openConnect();
    } else {
      _sendHeartbeat();
    }
  }
}
