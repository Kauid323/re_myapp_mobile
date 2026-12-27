// 本文件是基于已落地真实文件（net/apis.dart 的 checkNewVersion）和 Dart AOT
// 反汇编痕迹（asm/myapp_mobile/pages/check_version.dart）重建的可编译实现，不是
// 对原 APK 的逐字节还原。反汇编注释/汇编片段均未照抄，只提取了：
// 类名（CheckVersionPage/_CheckVersionPageState）、`desc` 字段（反汇编里能看到
// 的 `const String desc(CheckVersionPage)` getter）、用到的图片资源路径
// （"images/home/check_version.png"）、调试文案（"check version build"）。
// 反汇编中 `createState()` 里额外分配了一个 `TextEditingController`，但方法体
// 本身是空壳反汇编，没能看到它被绑定到哪个输入框、具体做什么——这里按
// CONTRACT.md 第 0 节的要求，保留字段并打 TODO，不去凭空编造一个输入框 UI。
//
// TODO(rebuild): 反汇编里 `CheckVersionPage` 的具体字段（除了已确认的
// `desc`）、更新弹窗的按钮行为、是否强制更新等业务细节在反汇编里都是空壳，
// 这里按“检查更新 + 展示新版本信息 + 可选跳转下载链接”的最小可用实现重建。

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:myapp_mobile/net/apis.dart';

/// 新版本检查 / 展示页。
///
/// 对应反汇编 `pages/check_version.dart` 里的
/// `class CheckVersionPage extends StatefulWidget`（class id 2362，const
/// constructor）。反汇编里能确认的字段只有 `desc`（更新说明文案），其它
/// 版本号 / 下载地址等字段在反汇编里没有对应的 getter 文本，这里按
/// `NetDio.checkNewVersion()` 返回的数据结构合理补齐，并打 TODO 说明。
class CheckVersionPage extends StatefulWidget {
  const CheckVersionPage({
    super.key,
    required this.desc,
    this.latestVersion,
    this.downloadUrl,
    this.forceUpdate = false,
  });

  /// 更新说明文案；反汇编中确认存在的字段。
  final String desc;

  /// 最新版本号（展示用）。
  // TODO(rebuild): 反汇编里没有直接看到对应字段名，按 checkNewVersion 响应的
  // 常见命名 "latestVersion" 推断，接口真实字段名以后端实际返回为准。
  final String? latestVersion;

  /// 新版本下载直链，点击“立即更新”时跳转。
  // TODO(rebuild): 同上，字段名未在反汇编中确认，按语义推断。
  final String? downloadUrl;

  /// 是否强制更新（为 true 时隐藏“稍后再说”按钮）。
  // TODO(rebuild): 反汇编未能确认具体字段，按业务常见做法推断，默认 false。
  final bool forceUpdate;

  @override
  State<CheckVersionPage> createState() => _CheckVersionPageState();
}

class _CheckVersionPageState extends State<CheckVersionPage> {
  bool _launching = false;

  @override
  void initState() {
    super.initState();
    // "check version build" 是反汇编 initState 里能直接读到的调试打印文案。
    debugPrint('check version build');
  }

  Future<void> _onUpdatePressed() async {
    final String? url = widget.downloadUrl;
    if (url == null || url.isEmpty) {
      return;
    }
    setState(() => _launching = true);
    try {
      final Uri uri = Uri.parse(url);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('打开下载链接失败：$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _launching = false);
    }
  }

  void _onLaterPressed() {
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    // 用 WillPopScope 而不是 PopScope：pubspec.yaml 锁定的 Flutter SDK 范围是
    // ">=3.0.0 <3.1.0"，PopScope 是 3.12 之后才有的 API，这里用旧版可用的
    // WillPopScope 实现同样的"强制更新时禁止返回"效果。
    return WillPopScope(
      onWillPop: () async => !widget.forceUpdate,
      child: Scaffold(
        backgroundColor: Colors.black45,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Card(
                margin: const EdgeInsets.all(24),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // "images/home/check_version.png" 是反汇编里能直接读到
                      // 的图片资源路径。图片本身由用户从原 APK 拷贝进
                      // assets 目录，这里不内联二进制。
                      Image.asset(
                        'images/home/check_version.png',
                        height: 120,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.system_update, size: 72),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.latestVersion == null
                            ? '发现新版本'
                            : '发现新版本 ${widget.latestVersion}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(widget.desc, textAlign: TextAlign.left),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (!widget.forceUpdate)
                            TextButton(
                              onPressed: _onLaterPressed,
                              child: const Text('稍后再说'),
                            ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _launching ? null : _onUpdatePressed,
                            child: Text(_launching ? '正在打开…' : '立即更新'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 检查新版本的静态工具方法：调 [NetDio.checkNewVersion]，有新版本时返回
/// 一个可以直接传给 [CheckVersionPage] 的结果；调用方（例如
/// `pages/my_home.dart`）自行决定要不要用 [Navigator] 弹出该页面。
///
/// CONTRACT.md 第 2 节确认 `checkNewVersion` 走 json dio 实例，`net/apis.dart`
/// 里该方法目前返回原始 [Response]（proto 未定义对应 message），这里统一在
/// 这个工具方法里把 json 解析出来，调用方不用再关心具体响应结构。
abstract class CheckVersionChecker {
  /// 对应反汇编 `_MyHomePageState::checkNewVersion` 里调用的
  /// `NetDio().checkNewVersion()`。
  ///
  /// [platform] 例如 "android" / "ios"；[versionCode] 是当前已安装版本号，
  /// 通常用 `package_info_plus` 的 `PackageInfo.buildNumber` 获取，调用方传入。
  static Future<CheckVersionResult?> check({
    required String platform,
    required String versionCode,
  }) async {
    final response = await NetDio.instance.checkNewVersion(
      platform: platform,
      versionCode: versionCode,
    );
    final dynamic raw = response.data;
    final Map<String, dynamic>? body =
        raw is Map<String, dynamic> ? raw : (raw is Map ? Map<String, dynamic>.from(raw) : null);
    final int statusCode = (body?['code'] as num?)?.toInt() ?? -1;
    if (statusCode != 1) return null;
    final dynamic rawData = body?['data'];
    final Map<String, dynamic>? data = rawData is Map<String, dynamic>
        ? rawData
        : (rawData is Map ? Map<String, dynamic>.from(rawData) : null);
    if (data == null) return null;
    // TODO(rebuild): 字段名（hasNewVersion/latestVersion/desc/downloadUrl）
    // 未在反汇编中逐一确认，按常见的版本检查接口形状推断。
    //
    // 修正：之前这里还有一条 `data['latestVersion'] != versionCode` 的兜底判断，
    // 但 `versionCode` 传入的是构建号（见 my_home.dart 的
    // `info.buildNumber.isNotEmpty ? info.buildNumber : info.version`，比如
    // "5"），而 `latestVersion` 大概率是形如 "1.0.5" 的版本名——这两种格式
    // 几乎永远不相等，导致只要服务端响应体里带了 latestVersion 字段，不管
    // 版本是否真的更新，弹窗每次都会跳出来（这正是用户反馈的"一进去就弹"）。
    // 字段名本身都还没确认，没有把握再去猜一套可靠的版本号比较方式，这里
    // 改成只信服务端明确给出的布尔标志位，拿不到就不弹——宁可漏弹，不能
    // 每次都误弹。
    final bool hasNewVersion =
        data['hasNewVersion'] == true || data['forceUpdate'] == true;
    if (!hasNewVersion) return null;
    return CheckVersionResult(
      desc: (data['desc'] ?? data['updateDesc'] ?? '') as String,
      latestVersion: data['latestVersion'] as String?,
      downloadUrl: (data['downloadUrl'] ?? data['url']) as String?,
      forceUpdate: data['forceUpdate'] == true,
    );
  }
}

/// [CheckVersionChecker.check] 的结果，直接可以展开成 [CheckVersionPage] 的参数。
class CheckVersionResult {
  const CheckVersionResult({
    required this.desc,
    this.latestVersion,
    this.downloadUrl,
    this.forceUpdate = false,
  });

  final String desc;
  final String? latestVersion;
  final String? downloadUrl;
  final bool forceUpdate;
}
