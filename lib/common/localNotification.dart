import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:myapp_mobile/common/global.dart';

/// 对应反汇编 `common/localNotification.dart` 中的
/// `class LocalNotificationManager`（class id, 工厂单例）。
///
/// 反汇编里能确认的方法：`factory LocalNotificationManager()`（单例工厂）、
/// `getPermission()`（申请通知权限）、`showNotification()`（展示通知）、
/// `selectNotification()`（点击通知回调）。具体的通知渠道 id/name、点击后
/// 跳转到哪个页面的业务逻辑在反汇编里是空壳，无法还原，用 TODO 标注。
class LocalNotificationManager {
  LocalNotificationManager._internal();

  static final LocalNotificationManager _localNotificationManager =
      LocalNotificationManager._internal();

  /// 单例工厂构造，对应反汇编里的
  /// `static LocalNotificationManager _localNotificationManager()`。
  factory LocalNotificationManager() => _localNotificationManager;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'myapp_mobile_message_channel';
  static const String _channelName = '消息通知';
  static const String _channelDescription = '聊天消息通知';

  bool _initialized = false;

  /// 初始化插件并申请通知权限；建议在 [Global.init] 之后、首次需要展示通知前调用一次。
  Future<void> init() async {
    if (_initialized) {
      return;
    }
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onSelectNotification,
    );
    await getPermission();
    _initialized = true;
  }

  /// 申请通知权限。
  ///
  /// 对应反汇编 `getPermission()`：调用链里只能确认
  /// `resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()`
  /// `.requestPermissions(alert: true, badge: true, sound: true)` 这一条
  /// （紧跟着还有三次 `print()` 调试日志，推测是打印权限申请结果）。
  ///
  /// TODO(rebuild): 反汇编调用链里**没有**看到对应的
  /// `AndroidFlutterLocalNotificationsPlugin.requestNotificationsPermission()`
  /// 调用——也就是说这个方法目前只确认了 iOS 分支的真实逻辑，Android 侧
  /// 可能是走的 AndroidManifest 静态声明权限（旧版 flutter_local_notifications
  /// 的常见做法），没有运行时请求。这里不编造一个没有证据的 Android 调用，
  /// Android 分支直接按"权限已在清单里声明"处理，返回当前的
  /// [Global.notification] 开关状态。
  Future<bool> getPermission() async {
    if (Platform.isIOS) {
      final bool? granted = await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      // ignore: avoid_print
      print('notification permission granted: $granted');
      return granted ?? false;
    }
    return Global.notification;
  }

  /// 展示一条本地通知。调用前会检查 [Global.notification] 开关。
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!Global.notification) {
      return;
    }
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    await _plugin.show(id, title, body, details, payload: payload);
  }

  /// 点击通知后的回调。
  ///
  /// TODO(rebuild): 反汇编 `selectNotification` 方法体在反汇编里信息很少，
  /// 具体"点击通知后跳转到哪个会话/页面"的业务逻辑无法还原。这里只是把
  /// [NotificationResponse]（内含 payload）通过 [Global.eventBus] 广播出去，
  /// 由上层（例如 main.dart 里监听 eventBus 的导航逻辑）决定具体跳转，不在
  /// 这里编造具体跳转行为。
  void _onSelectNotification(NotificationResponse response) {
    Global.eventBus.fire(response);
  }
}
