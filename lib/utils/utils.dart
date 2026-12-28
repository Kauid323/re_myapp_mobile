import 'dart:typed_data';

import 'package:fixnum/fixnum.dart';
import 'package:uuid/uuid.dart';

/// 对应反汇编 `utils/utils.dart` 中的 `abstract class Utils`（class id 527）。
///
/// 反汇编里能确认的静态方法名：getUUID / timestampToHrMin /
/// millisecondsTimestampToHrMin / getCurrentMsTimestampInt64 / getZeroInt64 /
/// isToday / isToyear / isPhoneNumber / isEmailNumber / getAvatarWithDefalut /
/// uint8List2Stream；具体正则表达式字面量、日期格式化细节大多是反汇编里的
/// 内联字符串常量，无法逐字提取，按通用实现重写。
abstract class Utils {
  /// 头像为空时的默认头像 URL，反汇编中能直接看到的字符串字面量。
  static const String _defaultAvatarUrl =
      'https://chat-img.jwznb.com/FpUbWjatCCCAaU-MYq0xCzhbD1B0';

  /// 生成不带横线的 UUID v4，例如 `3fa85f6457174562b3fc2c963f66afa`。
  static String getUUID() {
    return const Uuid().v4().replaceAll('-', '');
  }

  /// 把"秒级"时间戳格式化成时间文本（今天 `HH:mm`，今年 `M月d日 HH:mm`，往年带年份）。
  static String timestampToHrMin(int timestampSeconds) {
    return millisecondsTimestampToHrMin(timestampSeconds * 1000);
  }

  /// 把毫秒级时间戳格式化成时间文本（本地时区）。
  /// 今天 → `HH:mm`；今年 → `M月d日 HH:mm`；往年 → `yyyy年M月d日 HH:mm`。
  static String millisecondsTimestampToHrMin(int timestampMs) {
    if (timestampMs == 0) {
      return '';
    }
    final DateTime dt = DateTime.fromMillisecondsSinceEpoch(timestampMs);
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String mm = dt.minute.toString().padLeft(2, '0');
    final String hm = '$hh:$mm';
    if (isToday(timestampMs)) {
      return hm;
    }
    if (isToyear(timestampMs)) {
      return '${dt.month}月${dt.day}日 $hm';
    }
    return '${dt.year}年${dt.month}月${dt.day}日 $hm';
  }

  /// 当前毫秒时间戳，返回 [Int64]（和 proto 里 int64 字段的 Dart 类型保持一致）。
  static Int64 getCurrentMsTimestampInt64() {
    return Int64(DateTime.now().millisecondsSinceEpoch);
  }

  /// 返回值为 0 的 [Int64]，常用于给 proto 的 int64 字段占位默认值。
  static Int64 getZeroInt64() => Int64.ZERO;

  /// 判断给定毫秒时间戳是否是"今天"（本地时区）。
  static bool isToday(int timestampMs) {
    final DateTime target = DateTime.fromMillisecondsSinceEpoch(timestampMs);
    final DateTime now = DateTime.now();
    return target.year == now.year &&
        target.month == now.month &&
        target.day == now.day;
  }

  /// 判断给定毫秒时间戳是否是"今年"（本地时区）。
  static bool isToyear(int timestampMs) {
    final DateTime target = DateTime.fromMillisecondsSinceEpoch(timestampMs);
    final DateTime now = DateTime.now();
    return target.year == now.year;
  }

  // 手机号正则是反汇编里能直接读到的完整字符串字面量（没有删减）：
  static final RegExp _phoneRegExp = RegExp(
    r'^((13[0-9])|(15[^4])|(166)|(17[0-8])|(18[0-9])|(19[8-9])|(147,145))\d{8}$',
  );

  /// 判断是否是手机号。正则取自反汇编 `isPhoneNumber()` 里的字符串字面量，
  /// 逐字还原，不是通用规则（留意 `(147,145)` 这个分组看起来像是原作者的
  /// 笔误——按字面意思它是在匹配字符串 "147,145" 本身，而不是 147/145
  /// 开头，这里原样保留，不替作者"修正"）。
  static bool isPhoneNumber(String value) => _phoneRegExp.hasMatch(value);

  /// 判断是否是邮箱地址。
  ///
  /// 反汇编 `isEmailNumber()` 其实**没有**用 RegExp——它只是对入参字符串
  /// 做了一次动态方法分发，传入字面量 `"@"`，从调用约定（2 个参数、
  /// 布尔结果）看就是 `value.contains('@')`，逻辑比想象中简单得多。
  static bool isEmailNumber(String value) => value.contains('@');

  /// 头像 URL 为空时返回默认头像地址。
  static String getAvatarWithDefalut(String? url) {
    if (url == null || url.isEmpty) {
      return _defaultAvatarUrl;
    }
    return url;
  }

  /// 把一段字节数据包装成单次 Stream，供需要 `Stream<List<int>>` 的上传 API
  /// 使用（例如 dio 的 `MultipartFile.fromStream`、七牛上传等）。
  static Stream<List<int>> uint8List2Stream(Uint8List bytes) {
    return Stream<List<int>>.fromIterable(<List<int>>[bytes]);
  }
}
