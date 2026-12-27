import 'dart:convert';
import 'dart:io';

import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';

import 'package:myapp_mobile/net/apis.dart';

/// 封装七牛云文件上传。
///
/// 对应反汇编 `utils/qiniu.dart` 中的 `class Qiniu`（class id 528）的
/// `upload()` 方法，完整调用链是：
/// 1. `NetDio().getQiniuTokenApi()`（await）拿到上传凭证接口的原始响应；
/// 2. `JsonCodec.decode(response)` 解析 JSON，再取 `['data']['token']`
///    （两个字符串字面量 "data" / "token" 在反汇编里都能直接看到），并
///    校验它是 `String` 类型；
/// 3. `qiniu_flutter_sdk` 的 `Storage()`（反汇编里能看到它内部又包了一层
///    `qiniu_sdk_base` 的 `Storage()`，这是该 SDK 自己的实现细节，调用方
///    不需要关心）；
/// 4. `File(path)`（dart:io）；
/// 5. `Storage().putFile(file, token)`（await）；
/// 6. 返回 putFile 结果里的字段（反汇编里是直接从返回对象的某个字段取值
///    后 return，结合 `qiniu_flutter_sdk` 的 `PutResponse` 一般会有 `key`
///    字段，这里按返回"上传后的文件 key"处理）。
///
/// TODO(rebuild): `getQiniuTokenApi()`、`net/apis.dart` 还在被其它任务
/// 实现，这里只按名字假设它存在、返回一个 JSON 字符串（或已经是
/// `Map`/`dynamic`，两种都做了兼容）。如果实际签名不同，需要调整本文件。
class Qiniu {
  Qiniu._();

  /// 上传一个本地文件到七牛云，成功返回文件 key；失败返回 null。
  ///
  /// [filePath] 对应反汇编里直接 `File(path)` 用到的路径参数。
  static Future<String?> upload(String filePath) async {
    final dynamic tokenResponse = await NetDio().getQiniuTokenApi();
    final String? token = _extractToken(tokenResponse);
    if (token == null) {
      // TODO(rebuild): 反汇编里没有看到拿不到 token 时的分支处理，
      // 这里选择直接放弃上传并返回 null，不编造具体的错误提示行为。
      return null;
    }

    final File file = File(filePath);
    final Storage storage = Storage();
    try {
      final PutResponse response = await storage.putFile(file, token);
      return response.key;
    } catch (e) {
      // TODO(rebuild): 反汇编里 upload() 本身没有看到 try/catch 包裹
      // putFile 调用，上传失败时具体怎么处理（重试/抛出/返回 null）没能
      // 确认，这里选择静默返回 null，避免把未验证的重试逻辑编造成"已确认"
      // 的行为。
      return null;
    }
  }

  /// 从 `getQiniuTokenApi()` 的响应里取出 `data.token`。
  ///
  /// 对应反汇编里的 `jsonDecode(response)['data']['token']`。
  static String? _extractToken(dynamic tokenResponse) {
    try {
      final dynamic decoded =
          tokenResponse is String ? jsonDecode(tokenResponse) : tokenResponse;
      if (decoded is Map) {
        final dynamic data = decoded['data'];
        if (data is Map) {
          final dynamic token = data['token'];
          if (token is String) {
            return token;
          }
        }
      }
    } catch (_) {
      // TODO(rebuild): 解析失败时的具体行为未能从反汇编确认。
    }
    return null;
  }

  /// 把 `upload()` 返回的七牛 key 拼成可访问的完整图片/文件 URL。
  ///
  /// `pages-dashboard-rebuild` 任务核对反汇编时发现调用方（`edit_user_avatar.dart`
  /// 等）实际调的是 `Qiniu.genUrlByQiniuKey()`，而不是在页面层自己手工拼 URL字符串，
  /// 这里补上这个方法，域名和 `Utils.getAvatarWithDefalut()` 用的默认头像同一个
  /// 图片域名 `https://chat-img.jwznb.com/`（反汇编证据来自 utils.dart 任务，
  /// 具体到 `genUrlByQiniuKey()` 内部是否还有查询参数/签名没有确认，按最简单的
  /// "域名 + key" 拼接实现，打 TODO）。
  // TODO(rebuild): 反汇编中 genUrlByQiniuKey() 方法体本身是否只是简单拼接，还是
  // 带了签名/过期时间参数，没能确认，这里是最小可用实现。
  static String genUrlByQiniuKey(String key) {
    if (key.isEmpty) return '';
    return 'https://chat-img.jwznb.com/$key';
  }
}
