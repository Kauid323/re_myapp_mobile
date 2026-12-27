// 本文件最初基于已落地真实文件（net/apis.dart 的 checkNewVersion）和 Dart AOT
// 反汇编痕迹（fby/asm/myapp_mobile/pages/check_version.dart，对应云湖旧版本）
// 重建，现在按新版本（1.0.12+13）反汇编
// （out/asm/myapp_mobile/pages/check_version.dart，+488 行）同步更新，不是
// 对原 APK 的逐字节还原。反汇编注释/汇编片段均未照抄，只提取了：
// 类名（CheckVersionPage/_CheckVersionPageState）、字段语义、字符串字面量、
// 调用链（Navigator.push/pop、Dialog 分配）。
//
// 【结构性修正，新旧两版共同证实，不是本次新增】`build()` 的返回值一路构造到
// 最后分配的是 `Dialog(...)`（`insetAnimationDuration`/`insetAnimationCurve`/
// `insetPadding`/`clipBehavior`/`child` 几个字段都能在反汇编里对上），而不是
// 之前误写的 `Scaffold`。也就是说 `CheckVersionPage` 本身只是一块对话框内容，
// 应该由调用方用 `showDialog()` 弹出，而不是 `Navigator.push` 成一个整页路由。
// 这个结构性问题旧版本反汇编里其实也能看出来（新旧两版 Dialog 分配代码几乎
// 一样），本次借着比对新版本一并修正。
//
// 新旧两版对比（结合新旧 `objs.txt` 堆转储核实对象里的真实字符串）发现并修正
// 的几处：
// 1. 两个按钮的真实文案一直是 "关 闭" 和 "去官网下载"（按反汇编引用的对象地址
//    在 objs.txt 里查到）——不是之前占位的 "稍后再说"/"立即更新"。
// 2. 旧版本 "去官网下载" 按钮的 onPressed 是一个完全空壳的 async 闭包（只做了
//    async 样板代码就直接 complete，没有任何 Navigator/网络调用），新版本里
//    这个按钮才第一次真正接上了业务逻辑：
//    `Navigator.push(MaterialPageRoute(builder: (_) => WebViewCustom(...)))`，
//    跳转地址是反汇编里能直接读到的固定字符串 "http://myapp.jwzhd.com/"，标题
//    是 "云湖社交"——都是写死的常量，不是从 `checkNewVersion` 接口返回的某个
//    "下载链接" 字段拼出来的（反汇编里这段闭包完全没有访问 widget 的任何字段）。
//    "关 闭" 按钮对应的闭包只做了 `Navigator.of(context).pop()`，没有别的逻辑。
// 3. `initState()` 在新版本里是纯空壳（只 `return null`），旧版本里能读到的调试
//    打印 "check version build" 字符串在新版本的字符串池里已经不存在了，这里
//    去掉对应的 `debugPrint`。
// 4. 弹窗新增了标题 "提示" 和说明行 "软件有新版本可升级："——这两个字符串只在
//    新版本的字符串池里出现，旧版本没有，按新版本内容更新文案。
// 5. `widget` 对象本身在 build() 里被连续两跳取字段：先取 `widget.field_b`
//    （和字面量 "V" 拼接后用 `SelectableText` 展示——例如呈现 "V1.0.12" 这样的
//    版本号行），再取 `widget.field_f`（对应已确认的 `desc` getter，同样用
//    `SelectableText` 展示）。`field_b` 在新旧两版都稳定存在于这个位置，这证明
//    `CheckVersionPage` 确实还有一个"版本号"字段，不是向壁虚造——这里按语义
//    命名为 `latestVersion`，具体字段名本身反汇编里没有符号，但它的存在和用途
//    (拼 "V"+版本号展示) 有直接证据支持。
// 6. 之前占位的 `downloadUrl`/`forceUpdate` 两个字段在两版反汇编里都找不到任何
//    读取证据——"去官网下载"按钮跳转的是写死的常量 URL，不经过任何 widget 字段，
//    已确认是死字段，这版直接去掉，避免无依据的字段继续留在公开 API 里。
//    是否要阻止用户直接返回（强制更新）这件事，反汇编没有证据表明是
//    `CheckVersionPage` 自己（内部没有 WillPopScope/PopScope 之类的拦截逻辑），
//    这类控制更可能是调用方 `showDialog(barrierDismissible: ...)` 的职责，交给
//    `my_home.dart` 处理。
//
// 另外，新旧两版反汇编的 `createState()` 里都额外分配了一个
// `TextEditingController`，方法体同样是空壳，没能看到它绑定到哪个输入框、
// 具体做什么——按 CONTRACT.md 第 0 节的要求继续保留这处 TODO，不凭空编造一个
// 输入框 UI；这个 controller 在新版本 build() 里同样没有被引用到，所以这里
// 也不在 build() 里强行用上它。

import 'package:flutter/material.dart';

import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/webview.dart';

/// 新版本检查 / 展示弹窗内容。
///
/// 对应反汇编 `pages/check_version.dart` 里的
/// `class CheckVersionPage extends StatefulWidget`（class id 2492，const
/// constructor）。`build()` 返回的是 `Dialog(...)`，所以这个 widget 应该通过
/// `showDialog(context: context, builder: (_) => CheckVersionPage(...))` 弹出，
/// 而不是用 `Navigator.push` 当成整页路由——见下方 [CheckVersionChecker] 的
/// 文档说明和 `my_home.dart` 里的实际调用方式。
class CheckVersionPage extends StatefulWidget {
  const CheckVersionPage({
    super.key,
    required this.desc,
    this.latestVersion,
  });

  /// 更新说明文案；反汇编中确认存在的字段（`const String desc(CheckVersionPage)`
  /// getter 直接读取）。
  final String desc;

  /// 最新版本号，弹窗里以 "V"+这个值的形式展示（反汇编里能确认 widget 上还有
  /// 一个字段被这样拼接展示，具体字段名按语义推断）。
  final String? latestVersion;

  @override
  State<CheckVersionPage> createState() {
    // 反汇编 `createState()` 里确实额外分配了一个 `TextEditingController`，
    // 但方法体是空壳，没能看到它绑定到哪个输入框——这里不强行编造一个输入框
    // UI，只是如实记录这个 TODO。
    // TODO(rebuild): TextEditingController 的真实用途未能还原。
    return _CheckVersionPageState();
  }
}

class _CheckVersionPageState extends State<CheckVersionPage> {
  void _onClosePressed() {
    // 对应反汇编里"关 闭"按钮的 onPressed 闭包：只做了 Navigator.of(context).pop()，
    // 没有别的逻辑。
    Navigator.of(context).pop();
  }

  Future<void> _onGoOfficialSitePressed() async {
    // 对应反汇编里"去官网下载"按钮的 onPressed 闭包（新版本才接上的真实逻辑）：
    // 跳转到站内 WebViewCustom 页面，URL 和标题都是反汇编里能直接读到的固定
    // 字符串常量，不经过任何 widget 字段。
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const WebViewCustom(
          url: 'http://myapp.jwzhd.com/',
          title: '云湖社交',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 318),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // "images/home/check_version.png" 是反汇编里能直接读到的图片资源
            // 路径。图片本身由用户从原 APK 拷贝进 assets 目录，这里不内联
            // 二进制。
            Image.asset(
              'images/home/check_version.png',
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox(height: 80),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // "提示" 是新版本反汇编里新增的弹窗标题字符串。
                  const Text(
                    '提示',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (widget.latestVersion != null)
                    SelectableText(
                      'V${widget.latestVersion}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  const SizedBox(height: 12),
                  // "软件有新版本可升级：" 是新版本反汇编里新增的说明行字符串。
                  const Text(
                    '软件有新版本可升级：',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(widget.desc),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _onClosePressed,
                    child: const Text('关 闭'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _onGoOfficialSitePressed,
                    child: const Text('去官网下载'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 检查新版本的静态工具方法：调 [NetDio.checkNewVersion]，有新版本时返回
/// 一个可以直接展开给 [CheckVersionPage] 的结果。
///
/// 调用方（`pages/my_home.dart`）应该用
/// `showDialog(context: context, builder: (_) => CheckVersionPage(...))` 弹出，
/// 而不是 `Navigator.push`——见上面 [CheckVersionPage] 文档：它的 `build()`
/// 直接返回一个 `Dialog`，这是反汇编证实的结构事实，不是本文件自己的设计选择。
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
    final Map<String, dynamic>? body = raw is Map<String, dynamic>
        ? raw
        : (raw is Map ? Map<String, dynamic>.from(raw) : null);
    final int statusCode = (body?['code'] as num?)?.toInt() ?? -1;
    if (statusCode != 1) return null;
    final dynamic rawData = body?['data'];
    final Map<String, dynamic>? data = rawData is Map<String, dynamic>
        ? rawData
        : (rawData is Map ? Map<String, dynamic>.from(rawData) : null);
    if (data == null) return null;
    // TODO(rebuild): checkNewVersion 响应体里具体哪个字段表示"有新版本"、哪个
    // 字段是版本号/更新说明，在反汇编里没有逐一确认（`net/apis.dart` 里这个
    // 接口本身也只是 TODO 占位的 Map 请求，没有对应的 proto message）。这里
    // 只信服务端明确给出的布尔标志位 `hasNewVersion`，拿不到就不弹——宁可漏
    // 弹，也不要像之前那样拿版本号字符串做不严谨的不等比较，导致每次打开都
    // 误弹（这是之前反馈过的问题，versionCode 传入的是构建号而
    // latestVersion 大概率是形如 "1.0.5" 的版本名，两者几乎永远不相等）。
    final bool hasNewVersion = data['hasNewVersion'] == true;
    if (!hasNewVersion) return null;
    return CheckVersionResult(
      desc: (data['desc'] ?? data['updateDesc'] ?? '') as String,
      latestVersion: data['latestVersion'] as String?,
      forceDismissGuard: data['forceUpdate'] == true,
    );
  }
}

/// [CheckVersionChecker.check] 的结果。
class CheckVersionResult {
  const CheckVersionResult({
    required this.desc,
    this.latestVersion,
    this.forceDismissGuard = false,
  });

  final String desc;
  final String? latestVersion;

  /// 是否应该阻止用户点击弹窗外区域直接关闭（对应调用方
  /// `showDialog(barrierDismissible: !forceDismissGuard)`）。
  // TODO(rebuild): `CheckVersionPage` 自身的 build() 没有任何阻止返回/关闭的
  // 逻辑（没有 WillPopScope/PopScope），这类"强制更新"控制反汇编里没有确凿
  // 证据，按业务常见做法放在调用方的 showDialog 参数上，不在弹窗内容本身。
  final bool forceDismissGuard;
}
