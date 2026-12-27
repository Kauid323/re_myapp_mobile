import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:qiniu_flutter_sdk/qiniu_flutter_sdk.dart';

import 'package:myapp_mobile/net/apis.dart';

/// 封装七牛云文件上传。
///
/// 对应反汇编 `utils/qiniu.dart` 中的 `class Qiniu`（class id 528/590）的
/// `upload()` 方法。**1.0.12+13 版反汇编比旧版本（1.0.4+5）多出约 190 行**，
/// 多出来的部分不是另一个方法，而是旧版本完全没有的"算 key"逻辑——旧版本
/// `putFile` 调用时压根没有自己算 key，这次把完整证据链重新摊开核对了一遍：
///
/// 1. `NetDio().getQiniuTokenApi()`（await）拿到上传凭证接口的原始响应；
/// 2. `JsonCodec.decode(response)` 解析 JSON，再取 `['data']['token']`
///    （两个字符串字面量 "data" / "token" 在反汇编里都能直接看到），并
///    校验它是 `String` 类型（这部分和旧版本一致，没有变化）；
/// 3. `qiniu_flutter_sdk` 的 `Storage()`；
/// 4. **新增**：`File(filePath).readAsBytes()`（await）读出文件全部字节；
/// 5. **新增**：用 `package:crypto` 的 `md5.convert(bytes)` 算出 MD5
///    （反汇编里常量池对象是 `Obj!_MD5<List<int>, Digest>`，精确是 MD5，
///    不是笼统的"某种 hash"），`.toString()` 转成十六进制字符串；
/// 6. **新增**：`filePath.split('.').last` 取文件扩展名；
/// 7. **新增**：拼出七牛上传用的 key = `"$md5Hex.$ext"`（反汇编里字符串
///    `+` 调用的参数顺序，摊开后确认是 md5 在前、扩展名在后，用 `.` 连接，
///    不是反过来）；
/// 8. 构造 `PutOptions(key: ..., ...)`（反汇编里还能看到 `PutOptions` 另外
///    赋值了几个字段：一个 bool `false`、一个 int `4`、一个 double `5`，
///    对应 `qiniu_flutter_sdk` 的 `PutOptions` 构造参数，但具体是哪几个
///    命名参数——比如 `forceByServer`/`partSize`/`maxPartRetryTimes` 之
///    类——反汇编只给字段存储顺序，没有参数名，没法 100% 精确映射，这里
///    只确定了 `key` 这一个字段，其余保持 `PutOptions` 默认值，不编造没有
///    证据的参数名）；
/// 9. `Storage().putFile(file, token, options: putOptions)`（await），
///    返回 `PutResponse`（反汇编里 async 包装的类型参数精确是
///    `<PutResponse>`，不是旧版本猜测的笼统 `dynamic`）。
///
/// TODO(rebuild): `getQiniuTokenApi()`、`net/apis.dart` 还在被其它任务
/// 实现，这里只按名字假设它存在、返回一个 JSON 字符串（或已经是
/// `Map`/`dynamic`，两种都做了兼容）。如果实际签名不同，需要调整本文件。
class Qiniu {
  Qiniu._();

  /// 上传一个本地文件到七牛云，成功返回上传后的七牛 key；失败返回 null。
  ///
  /// [filePath] 对应反汇编里 `File(path)` 用到的路径参数，同时也是算 MD5 /
  /// 取扩展名的输入。
  static Future<String?> upload(String filePath) async {
    final dynamic tokenResponse = await NetDio().getQiniuTokenApi();
    final String? token = _extractToken(tokenResponse);
    if (token == null) {
      // TODO(rebuild): 反汇编里没有看到拿不到 token 时的分支处理，
      // 这里选择直接放弃上传并返回 null，不编造具体的错误提示行为。
      return null;
    }

    final Storage storage = Storage();
    final File file = File(filePath);

    try {
      final List<int> bytes = await file.readAsBytes();
      // 精确是 MD5（反汇编常量池对象 Obj!_MD5<List<int>, Digest>），
      // 不是笼统的占位 hash。
      final String md5Hex = md5.convert(bytes).toString();
      // filePath.split('.').last —— 反汇编里对应 "." 字面量 + split +
      // _GrowableList.last 这一串调用。
      final String ext = filePath.split('.').last;
      final String key = '$md5Hex.$ext';

      final PutOptions putOptions = PutOptions(key: key);
      final PutResponse response =
          await storage.putFile(file, token, options: putOptions);
      return response.key;
    } catch (e) {
      // TODO(rebuild): 反汇编里 upload() 本身没有看到 try/catch 包裹
      // readAsBytes/putFile 调用，失败时具体怎么处理（重试/抛出/返回 null）
      // 没能确认，这里选择静默返回 null，避免把未验证的重试逻辑编造成
      // "已确认"的行为。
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
  /// **这次用 1.0.12+13 的反汇编核实了完整方法体**（之前 pages-dashboard-rebuild
  /// 任务只是从调用方反推出有这个方法，没有看到方法体本身）：反汇编里
  /// `genUrlByQiniuKey(String)` 就是单独一条字符串拼接指令——
  /// `"https://chat-img.jwznb.com/" + key`，没有签名、没有查询参数、没有
  /// 过期时间，是最简单的"域名 + key"拼接，和 `Utils.getAvatarWithDefalut()`
  /// 用的是同一个图片域名。之前文档里"是否带签名/过期参数没能确认"的 TODO
  /// 可以去掉了——反汇编证实了没有。
  static String genUrlByQiniuKey(String key) {
    if (key.isEmpty) return '';
    return 'https://chat-img.jwznb.com/$key';
  }
}
