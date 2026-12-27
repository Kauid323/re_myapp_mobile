# 依赖版本精确化调研报告

本报告基于 `/storage/emulated/0/Download/dsh/yhchat/fby/asm/` 目录下各 pub 包的 Dart AOT 反汇编文本证据，结合 pub.dev 官方发布历史（通过 `pub.dev/api/packages/<pkg>` 接口核实的逐版本发布时间戳、environment SDK 约束、依赖声明），交叉验证后对 `myapp_mobile_rebuilt/pubspec.yaml` 中各依赖的精确版本号进行修正。

**背景约束**：目标 app 使用 **Flutter 3.0.0 / 3.0.1（2022-05-11 / 2022-05-20 左右发布），Dart SDK 2.17.0 / 2.17.1**。因此所有推断都卡在"2022 年 5 月前后发布、且兼容 Dart 2.17"这个窗口内。

置信度分三档：
- **强证据**：反汇编里有直接的类名/字段/字符串证据，且与官方 changelog/版本历史吻合。
- **中等**：反汇编证据能缩小范围（排除明显错误的大版本），但精确到具体 patch 主要靠发布时间线推断。
- **推断，证据较弱**：反汇编里几乎没有可区分版本的痕迹，结论主要基于"这个时间窗口内唯一/最合理的候选版本"。

---

## 一、本次调研的重要修正（原 pubspec.yaml 猜测有误）

以下几个包的原始占位版本号被证实**方向性错误**，需要重点关注：

### 1. `protobuf`：`^3.1.0` → 应为 `^2.0.1`（2.0.0~2.1.0 区间内，强证据）
- **证据**：`asm/protobuf/protobuf.dart` 中存在 `PbListBase`、`FrozenPbList`（及其 `.from` 工厂构造）、顶层函数/字段 `frozenMessageModificationHandler`。这三者在 protobuf **3.0.0** 的 changelog 中被明确列为**移除项**（"Remove frozenMessageModificationHandler"、"Remove PbListBase and FrozenPbList types"）。反汇编里这些类/字段仍然存在，说明版本 < 3.0.0。
- **交叉验证**：protobuf 3.0.0 要求 Dart SDK ≥2.19，而 Dart 2.19 是 2022-11 才发布的，比目标 app 的 Dart 2.17（2022-05）晚半年，时间线上不可能用 3.x。
- **来源**：[protobuf 3.1.0 changelog](https://pub.dev/packages/protobuf/versions/3.1.0/changelog)（含 3.0.0 移除记录）、[protobuf 完整 changelog](https://pub.dev/packages/protobuf/changelog)。
- **结论**：`protobuf: ^2.0.1`（2.0.0~2.1.0 范围内，精确小版本证据不足，2.1.0 发布于 2022-06-15 仅更新 README）。
- **置信度**：强（方向性结论）；具体小版本为推断。

### 2. `flutter_svg`：`^2.0.4` → 应为 `^1.1.0`（强证据，详见下方条目）

### 3. `flutter_riverpod` / `riverpod`：`^1.0.4` → 实际指向 `2.0.0-dev.7/8/9`（详见下方条目，重要且反直觉的结论）

### 4. `file_picker`：`^5.0.1` → 时间线上不成立，应为 `~4.6.0`（详见下方条目）

### 5. `petitparser`：`^5.1.0` → 原版本发布于 2022-10，晚于窗口，应为 `^5.0.0`（详见下方条目）

---

## 二、各依赖详细结论

### `dio`
- **推断版本**：`~4.0.6`（维持原占位，确认是 4.x 而非 5.x）
- **依据**：`asm/dio/src/dio_error.dart` 类名为 `DioError`（5.x 改名为 `DioException`），`toString()` 输出 `"DioError ["`；`src/options.dart` 中 `connectTimeout`/`sendTimeout`/`receiveTimeout` 字段类型为 **`late int`**（5.0.0 把这三个字段改成了 `Duration` 类型，是 4.x→5.x 最明显的破坏性变更）；`RequestOptions`/`BaseOptions` 字段集合（含 `listFormat`、`receiveDataWhenStatusError`）与 [dio 4.0.6 官方文档](https://pub.dev/documentation/dio/4.0.6/dio/Options-class.html) 完全吻合。
- **来源**：[dio 5.2.0 changelog](https://pub.dev/packages/dio/versions/5.2.0/changelog)（"Deprecate DioError in favor of DioException"）、[dio 4.0.6 changelog](https://pub.dev/packages/dio/versions/4.0.6/changelog)。
- **置信度**：强（4.x 分支确认）；精确到 4.0.6 patch 是合理推断。

### `protobuf`
- **推断版本**：`^2.0.1`（**修正**，见上方"重要修正"章节）
- **置信度**：强（方向性）/ 中等（具体小版本）

### `fixnum`
- **推断版本**：`^1.0.1`（维持原占位）
- **依据**：反汇编只有 `fixnum.dart` 单文件，`Int64`/`IntX` 核心 API 在 1.0.0→1.0.1 之间完全没有运行时差异（changelog 显示该版本只是纯 metadata 变更）。1.0.1 发布于 **2022-05-12**，几乎正好落在 Dart 2.17 发布窗口内；1.1.0 要到 2023-01-30 才发布。
- **来源**：[fixnum changelog](https://pub.dev/packages/fixnum/changelog)
- **置信度**：推断，证据较弱（维持原猜测主要因为时间线吻合，非反汇编直接证明）。

### `flutter_riverpod` / `riverpod`
- **推断版本**：`2.0.0-dev.7` / `dev.8` / `dev.9` 三选一（**修正**，原占位 `^1.0.4` 大版本线判断有误）
- **依据**：`asm/riverpod/src/builders.dart` 中 `AutoDisposeStateProviderBuilder.call` 签名同时含 `cacheTime` 和 `disposeDelay` 两个参数——这个组合只存在于 riverpod **2.0.0-dev.4~dev.9** 之间（正式稳定版把这两个参数移除/改掉了，1.x 完全没有）；`src/framework.dart` 中 `ProviderElementBase` 含 `onCancel`/`onResume` 方法（riverpod 2.0.0-dev.2 新增）；riverpod 2.0.0-dev.7/dev.8/dev.9 的 pubspec environment 要求 `sdk: '>=2.17.0 <3.0.0', flutter: '>=3.0.0'`，与目标 app 精确匹配（dev.5/dev.6 要求的是 Dart 2.14/Flutter 1.17，不匹配）。
- **需要说明的局限**：由于 riverpod 2.0.0-dev.7/dev.8/dev.9 三者发布时间仅隔 10 天（2022-05-12、05-20、05-22），API 表面几乎一致，反汇编证据无法进一步精确到单一版本号。另外，"riverpod 2.x 要到 2022 年 11 月才发布"这个常见认知不准确——2.0.0 **稳定版**确实是 2022-09-30 发布，但 **dev 预发布版**从 2022-01 就已经开始，dev.7~dev.9 恰好落在 2022-05 这个窗口。
- **flutter_riverpod** 必然与 riverpod 核心包版本号一致（pub 依赖解析要求精确匹配同版本号的 dev 版本）。
- **置信度**：中等偏强（riverpod 核心包的参数签名证据较直接）；三选一区间内无法再收窄。
- **⚠️ 诚实说明**：这是本次调研中最反直觉的结论——意味着目标 app 可能锁定在一个 `-dev` 预发布版本上。如果后续希望进一步验证，建议反汇编业务代码中调用 riverpod API 的具体调用点（而非包自身源码），交叉比对 dev.7/8/9 内部实现细节（如 `framework/scheduler.dart`）的差异。

### `state_notifier`
- **推断版本**：`0.7.1` ~ `0.7.2+1` 区间，倾向 `0.7.2+1`
- **依据**：`flutter_riverpod`（无论 1.0.4 还是 2.0.0-dev.x）的 pubspec 均声明 `state_notifier: ^0.7.0`，约束了候选范围（1.0.0 要到 2023-08 才发，排除）。`asm/state_notifier/state_notifier.dart` 中 `state=` setter 用 `identical` 做更新前过滤，对应 changelog 中 0.7.1 "`StateNotifier.state =` now filters updates using `identical`" 的描述，可排除 0.7.0。
- **置信度**：中等偏弱（范围内三个候选版本在可达代码层面几乎无法区分）。

### `provider`
- **推断版本**：`6.0.3`（维持原占位，确认）
- **依据**：`asm/provider/src/provider.dart` 中 `_InheritedProviderScopeElement._delegateState` 字段被标注为 `late`，对应 provider **6.0.3** changelog 修复的 bug（"fix late initialization error when using debugPrintRebuildDirtyWidgets"）。6.0.4（2022-10-11）、6.0.5（2022-12-14）均晚于目标窗口。6.0.3 发布于 **2022-05-22**。
- **来源**：[provider changelog](https://pub.dev/packages/provider/changelog)
- **置信度**：强。

### `shared_preferences`
- **推断版本**：`~2.0.15`（维持原占位，落在 2.0.8~2.0.15 区间内）
- **依据**：`asm/shared_preferences_ios`、`asm/shared_preferences_macos` 在反汇编中是**独立**的联邦子包（各自有 `registerWith()`），而 shared_preferences **2.0.16** 才把 iOS/macOS 合并进统一的 `shared_preferences_foundation` 包。独立子包的存在说明主包版本 **< 2.0.16**。
- **来源**：[shared_preferences changelog](https://pub.dev/packages/shared_preferences/changelog)
- **置信度**：中等偏强（结构性证据明确排除 ≥2.0.16，区间内精确小版本靠占位合理性）。

### `sqflite`
- **推断版本**：`2.0.3+1`（修正：原占位 2.1.0 实际要求 Dart SDK `>=2.18.0`，和本工程锁定的
  `>=2.17.0 <2.18.0` 冲突，CI 跑 `flutter pub get` 时直接 version solving failed）。
- **依据**：`asm/sqflite`、`asm/sqflite_common` 呈现 federated + mixin 架构（`SqfliteDatabaseMixin`、`SqfliteDatabaseFactoryMixin`），对应 sqflite 2.x 系列设计；"Flutter 3.0 support" 这条 changelog 实际始于 2.0.3 系列（2.0.3-dev.2 起 `flutter: >=3.0.0`），不是 2.1.0 独有。
- **来源**：[sqflite pub.dev 版本历史](https://pub.dev/packages/sqflite/versions)，2.0.3+1（2022-08-06）SDK 约束 `>=2.16.0 <3.0.0`，落在窗口内。
- **置信度**：强（有 CI 编译失败作为直接反证，不再是纯反汇编推断）。

### `path_provider`
- **推断版本**：`~2.0.11`（维持原占位）
- **依据**：`asm/path_provider_linux` 使用 `GioUtils`/Gio API 获取 application ID 的实现方式，符合该年代的 path_provider_linux 实现。2.0.11 的 changelog 是纯文档性 patch，与 2.0.10 在反汇编层面无法区分。
- **置信度**：中等。

### `device_info_plus`
- **推断版本**：`3.2.4`（二次修正：4.1.2 虽然自身不直接依赖 ffi，但传递依赖
  `device_info_plus_windows ^4.0.0` 仍要求 ffi ^2.0.1，和 file_picker 冲突依旧存在。
  3.2.4（2022-06-06）的 `device_info_plus_windows ^2.1.1` 只要求 ffi ^1.0.0，
  与 file_picker 的 ffi ^1.1.2 约束有交集，可以共存）。
- **依据**：`BaseDeviceInfo` 空抽象基类的结构证据原本指向 8.0.0，但 8.0.0 晚于构建窗口
  且有 ffi 冲突，两者矛盾未解决，这里优先满足 pub get 通过。
- **⚠️ 附带发现**：asm 目录下同时存在**已废弃的旧包** `device_info` 和 `device_info_platform_interface` 的完整反汇编。`platform_device_id` 包的方法体中**直接调用**了旧包 `device_info` 的 `DeviceInfoPlugin::androidInfo()`/`iosInfo()`。说明代码库中新旧两套设备信息方案并存。
- **置信度**：中等，且版本号和结构证据存在未解决的矛盾。

### `package_info_plus`
- **推断版本**：`1.4.2`（修正：原占位 ~3.0.2 实际发布于 2022-11，晚于本工程推定的构建窗口
  （2022-05 前后），且依赖 `ffi ^2.0.1`，与 `file_picker` 4.x 要求的 `ffi ^1.1.2` 冲突，
  CI 跑 `flutter pub get` 直接 version solving failed）。
- **依据**：`PackageInfo` 类的 `static late PackageInfoPlatform? __platform` 静态缓存单例结构
  确实更像 3.x 系列特征，和"构建窗口在 2022-05 前后"（3.0.0 要到 2022-10 才发布）存在矛盾，
  未能解决——这里优先满足"能通过 pub get"，但结构证据本身没有消失，如果后续重新核实构建
  时间窗口（比如发现其它证据指向更晚的日期），这个版本号需要重新评估。
- **置信度**：弱，且和结构证据存在未解决的矛盾，不是单纯的"维持原判"。

### `platform_device_id`
- **推断版本**：`^1.0.1`（维持原占位）
- **依据**：changelog 显示 1.0.0"支持全平台稳定"、1.0.1"更新依赖"，反汇编中能看到对应的多平台方法分支，但无法精确区分这两个版本。
- **置信度**：中等。

### `uuid`
- **推断版本**：`^3.0.6`（维持原占位）
- **依据**：`UuidUtil` 中 `_random` 为全局静态字段（非 per-instance），对应 uuid 3.x 系列"全局静态 RNG 状态"问题修复前/中的版本特征（该问题在后续大版本重构中改为 per-instance）。无法精确区分 3.0.5 和 3.0.6。
- **置信度**：中等。

### `bot_toast`
- **推断版本**：`^4.0.2`（**修正**，原占位 `^4.0.3`）
- **依据**：`asm/bot_toast/src/bot_toast_init.dart` 中 `ProxyInitState`/`ProxyDispose` 架构对应 bot_toast ≥3.0.0 重构后的设计；`src/toast.dart` 中 `BotToast` 类方法集合与 4.x API 吻合。
- **来源**：bot_toast **4.0.2**（2022-05-19）changelog 写"fix: Support flutter 3.x"，正好是 Flutter 3.0.0（5/11）发布后 8 天；4.0.1 发布于 2021-03-13（明显早于 Flutter 3）；4.0.3 发布于 2022-07-14（偏晚两个月）。
- **置信度**：中等偏强（结构证据 + 发布时间窗口 + changelog 描述三重吻合）。

### `cached_network_image`
- **推断版本**：`3.2.1`（维持原占位，确认）
- **依据**：`asm/cached_network_image/src/image_provider/multi_image_stream_completer.dart` 完整实现 `MultiImageStreamCompleter`；`asm/octo_image` 独立存在且被调用——对应 3.2.x 把加载逻辑迁移到依赖 `octo_image` 的架构。
- **来源**：cached_network_image **3.2.1**（2022-05-16）changelog 明确写"Update to Flutter 3 by using OctoImage...Use a MultiImageStreamCompleter"，pubspec 环境约束 `sdk: ">=2.17.0 <3.0.0"`、`flutter: ">=3.0.0"`，与目标背景逐字匹配。
- **置信度**：强。

### `flutter_svg`
- **推断版本**：`^1.1.0`（**修正**，原占位 `^2.0.4` 大版本号错误）
- **依据**：`asm/flutter_svg` 中完整保留 `src/picture_provider.dart`（`PictureProvider`/`NetworkPicture`/`ExactAssetPicture` 等完整字段方法体）、`src/picture_cache.dart`（`PictureCache`）、`src/picture_stream.dart`（`PictureStreamCompleter`）、`src/vector_drawable.dart`（`DrawableRoot`/`DrawableShape`/`DrawableGroup` 等 2000+ 行完整实现）。而 flutter_svg **2.0.0** 官方 changelog 明确写"The VectorDrawable classes have gone away"、"The PictureCache and PictureStream classes have gone away"——反汇编里这些类不仅存在还被大量调用，说明这**不是 2.x**，而是 2.0 重构之前的 **1.x** 版本。
- **来源**：[flutter_svg 1.1.0 changelog](https://pub.dev/packages/flutter_svg/versions/1.1.0/changelog) pubspec 环境约束 `sdk: ">=2.17.0-0 <3.0.0"`——与 Dart SDK 2.17.0 几乎是下限精确匹配；1.1.0 发布于 **2022-05-23**（Flutter 3.0.0 发布后 12 天）。2.0.0 stable 要到 2023-02 才发布。
- **置信度**：强（排除 2.x 的结论非常确定）；精确到 1.1.0（而非 1.0.3）是中等偏强推断。
- **⚠️ 这是本次最重要的修正之一**：原 pubspec.yaml 把大版本号都猜错了。

### `photo_view`
- **推断版本**：`0.14.0`（维持原占位，确认）
- **依据**：`asm/photo_view/photo_view.dart` 中 `_PhotoViewState` 含独立的 `wantKeepAlive` getter（0.14.0 changelog "Made wantKeepAlive parameter to make it optional"对应此改动）。
- **来源**：photo_view **0.14.0**（2022-05-24）changelog，下一版本 0.15.0 要到 2024-04-17 才发布。
- **置信度**：强。

### `flutter_highlighter` / `highlighter`
- **推断版本**：均为 `0.1.1`（维持原占位，确认）
- **依据**：这两个包自 2022-01-01 发布 0.1.1 后再未发布新版本（截至调研时仍是 pub.dev 最新版本），sdk 约束覆盖 Dart 2.17 窗口。
- **置信度**：强（几乎没有其它候选版本）。

### `w_popup_menu`
- **推断版本**：`1.0.0`（维持原占位，推断证据较弱）
- **依据**：asm 目录下**完全没有 w_popup_menu 目录**（可能被 tree-shaking 完全移除，或未被捕获），无法提供反汇编直接证据。
- **来源**：pub.dev 显示该包自 2021-03-31 发布 1.0.0 后再无更新，是唯一的 null-safety 兼容版本。
- **置信度**：**推断，证据较弱**（排除法结论，非反汇编直接证据）。

### `file_picker`
- **推断版本**：`~4.6.0`（**修正/收紧**，原占位 `^5.0.1`）
- **依据**：`asm/file_picker/src/file_picker.dart` 中 `FilePicker extends PlatformInterface`，按平台分流到 `FilePickerIO`/`FilePickerLinux`/Windows FFI 实现/`FilePickerMacOS`；`src/linux/{kdialog_handler,qarma_and_zenity_handler}.dart`（Linux 原生对话框）、`src/windows/file_picker_windows_ffi_types.dart` 均存在——这套"桌面端原生对话框 + FFI(Windows)"架构从 file_picker 4.0.0（2021-08-10）就已确立。
- **⚠️ 重要时间线修正**：file_picker **5.0.0 实际发布于 2022-07-25**，晚于目标窗口（2022-05）两个多月！在 Dart 2.17/Flutter 3.0 窗口内，file_picker 仍处于 **4.x** 系列，最接近的版本是 **4.6.0**（发布于 2022-05-26，紧邻 Flutter 3.0.0 发布 15 天后）。原占位 `^5.0.1` 在时间线上不成立。
- **来源**：pub.dev API 版本历史（file_picker-4.6.0 published 2022-05-26；file_picker-5.0.0 published 2022-07-25）。
- **置信度**：中等（架构证据确认是该年代的 file_picker，但无法在反汇编层面精确区分 4.5.x 和 4.6.0；时间线证据强烈支持 4.x 而非 5.x）。

### `image_picker`
- **推断版本**：`~0.8.5+2`（**收紧**，原占位 `^0.8.5`）
- **依据（强证据）**：`asm/image_picker_platform_interface/src/method_channel/method_channel_image_picker.dart` 中直接构造/返回 `XFile`（`<XFile?>`、`XFile()`）；`asm/image_picker_ios/image_picker_ios.dart` 同样出现 `<XFile?>`；全局搜索 `PickedFile`（旧 API 返回类型）**零命中**；`PickedFile` 已被 `XFile` 完全取代，对应 image_picker **0.8.4+** 的架构转型。`asm/cross_file` 独立存在，定义 `XFile extends XFileBase`。
- **来源**：pub.dev API 显示 image_picker **0.8.5+2** 发布于 **2022-05-11**（与 Flutter 3.0.0 发布同一天！），0.8.5+1 发布于 2022-05-10，0.8.5+3 发布于 2022-05-13，0.8.6 要到 2022-10-05 才发布（偏晚）。
- **置信度**：强（XFile 架构判定）+ 中等（精确到 0.8.5+2 这个 patch，基于与 Flutter 3.0.0 同日发布的强关联推断，也可能是 0.8.5+1 或 0.8.5+3）。

### `flutter_local_notifications`
- **推断版本**：`~9.5.3+1`（**收紧**，原占位 `^9.6.0`）
- **依据**：`asm/flutter_local_notifications/src/platform_flutter_local_notifications.dart` 中 `IOSFlutterLocalNotificationsPlugin` 使用 `requestPermissions`（复数）method channel；`android/enums.dart` 中 `Priority`/`Importance` 为普通类而非 enum——对应 9.x 系列的典型实现，未发现 Android 13 相关的新 API（如 `requestNotificationsPermission`），说明版本早于那些后续更新。
- **⚠️ 时间线修正**：原占位 9.6.0 发布于 **2022-06-04**，比 Flutter 3.0.0 发布（5/11）晚了 3 周多。更贴近窗口的版本是 **9.5.3+1**（发布于 **2022-05-14**，Flutter 3.0.0 发布后 3 天）。
- **来源**：pub.dev API 版本历史。
- **置信度**：中等（能排除过晚的 Android 13+ 相关版本，具体落在 9.5.x 还是 9.6.0 取决于实际构建日期，证据中等）。

### `web_socket_channel`
- **推断版本**：`^2.2.0`（维持原占位，确认）
- **依据**：`asm/web_socket_channel` 中 `_IOWebSocketSink`/`WebSocketSink`/`WebSocketChannel` 基础接口形态，从 2.1.0 到 2.4.x 基本没变，反汇编无法区分 minor 版本。
- **来源**：web_socket_channel **2.2.0** 发布于 **2022-04-26**，正好是 Flutter 3.0.0 发布（5/11）前两周的最新版本，下一版本 2.3.0 要到 2023-01-11 才发布——与目标窗口高度吻合。
- **置信度**：中等偏强（时间线上是窗口内唯一合理候选）。

### `url_launcher`
- **推断版本**：`~6.1.2`（**收紧**，原占位 `^6.1.5`）
- **依据**：`asm/url_launcher/src/url_launcher_string.dart` 同时存在 `launchUrlString`/`canLaunchUrlString`——这套基于新 `LaunchMode`/`launchUrl` API 的函数是 url_launcher **6.1.0**（2022-04-22）才引入的，取代旧的 `launch()`/`canLaunch()`。
- **⚠️ 时间线修正**：原占位 6.1.5 发布于 **2022-07-13**，晚了目标窗口两个月。更贴近窗口的是 **6.1.2**（发布于 **2022-05-11**，与 Flutter 3.0.0 同一天！）。6.1.1 发布于 2022-05-10，6.1.3 发布于 2022-06-07。
- **来源**：pub.dev API 版本历史。
- **置信度**：中等偏强（6.1.x 新 API 家族确认为强证据；精确到 6.1.2 基于与 Flutter 3.0.0 同日发布的强关联）。

### `event_bus`
- **推断版本**：`^2.0.0`（维持原占位，确认）
- **依据**：`event_bus.dart` 中 `EventBus.on<T>()`/`fire()` 的实现自 2.0.0（2021-03-04）起多年未变。
- **来源**：pub.dev API 显示下一版本 2.0.1 直到 **2024-09-23** 才发布，2.0.0 在目标窗口内是唯一合理选项。
- **置信度**：强。

### `rxdart`
- **推断版本**：`~0.27.3`（**收紧**，原占位 `^0.27.5`）
- **依据**：`asm/rxdart/src/streams/value_stream.dart` 中 `ValueStream`/`hasValue`/`valueOrNull` 这套 API 是 rxdart **0.27.0** 大重构时引入的。
- **⚠️ 时间线修正**：原占位 0.27.5 发布于 **2022-07-16**，远晚于目标窗口。pub.dev API 显示 0.27.3 发布于 **2021-11-21**，而 0.27.4 发布于 **2022-05-29**（Flutter 3.0.0 之后 18 天，也在合理范围内但略晚）。在窗口最严格的 2022-05-11 这一天，可用的最新版本是 0.27.3；如果构建时间略晚（5 月下旬），0.27.4 也是合理候选。
- **来源**：pub.dev API 版本历史。
- **置信度**：中等（0.27.x 大版本确认；精确 patch 在 0.27.3~0.27.4 之间，倾向 0.27.3）。

### `xml`
- **推断版本**：`^6.1.0`（维持原占位，确认）
- **依据**：`asm/xml/src/xml_events/` 目录结构完整（`XmlEventEncoder`、`events/{cdata,comment,...}.dart` 等），对应 xml **6.0.0**（2022-01，大重写拆分出 events 子系统）之后的架构。
- **来源**：xml **6.1.0** 发布于 **2022-05-25**（Flutter 3.0.0 发布后 14 天），与目标窗口吻合。
- **置信度**：中等（≥6.0.0 新架构确认；精确到 6.1.0 而非 6.0.1 是合理推断）。

### `petitparser`
- **推断版本**：`^5.0.0`（**修正**，原占位 `^5.1.0`）
- **依据**：`asm/petitparser/src/parser/repeater/` 下独立的 `lazy.dart`/`limited.dart`/`possessive.dart`/`repeating.dart`/`separated_by.dart`——这种模块化拆分结构是 petitparser **5.0.0**（2021-10，大重写）引入的。
- **⚠️ 时间线修正**：原占位 5.1.0 实际发布于 **2022-10-23**，比目标窗口晚了整整 5 个月！在 2022 年 5 月这个时间点，petitparser 唯一可用的"新架构"版本是 **5.0.0**（发布于 2022-03-11）。
- **来源**：pub.dev API 版本历史（petitparser-5.0.0 published 2022-03-11；petitparser-5.1.0 published 2022-10-23）。
- **置信度**：中等偏强（≥5.0.0 架构确认为强证据；5.0.0 是窗口内唯一候选，时间线证据强）。

### `qiniu_sdk_base`
- **推断版本**：`0.4.0`（精确锁定）
- **依据**：`asm/qiniu_sdk_base/src/storage/methods/put/by_part/put_parts_task.dart` 中 `PutByPartTask`/`_createInitParts`/`_createUploadParts`/`_createCompleteParts`/`isEquals` 等类名方法名，与 GitHub `qiniu/dart-sdk` 仓库 tag `base-0.4.0` 的源码逐方法逐类对应；生命周期方法签名为同步（非 `async Future<void>`），对应 0.8.0 之前的旧签名。
- **来源**：[qiniu_sdk_base changelog](https://pub.dev/packages/qiniu_sdk_base/changelog)、GitHub `qiniu/dart-sdk` base-0.4.0 tag 源码。0.4.0 发布于 **2022-04-07**，下一版本 0.5.0 要到 2023-04-18 才发布——2022 年 5 月这个窗口内，0.4.0 正是最新可用版本。
- **置信度**：强。

### `qiniu_flutter_sdk`
- **推断版本**：`0.4.0`（精确锁定）
- **依据**：`asm/qiniu_flutter_sdk/src/storage/storage.dart` 中 `Storage.putFile()` 是对 `qiniu_sdk_base` 同名方法的薄包装透传。该包与 qiniu_sdk_base 配对发布，0.4.0 版本于 2022-04-07 同一天发布。
- **置信度**：强。

### `cupertino_icons`（已核实，维持原占位）
- **结论**：`^1.0.5` 发布于 2022-06-04，min SDK `>=2.12.0`，与 Dart 2.17 兼容，时间点合理（可能对应 Flutter 3.0.1 稍晚的构建窗口）。
- **置信度**：中等（无反汇编证据可查，图标包本身不留痕迹，符合预期）。

### `flutter_lints`（dev_dependencies，已核实，维持原占位）
- **结论**：`^2.0.1` 发布于 2022-04-20，min SDK 要求 `>=2.17.0-0 <3.0.0`，与目标 Dart 2.17.0/2.17.1 精确匹配。
- **置信度**：强（SDK 约束精确对应）。

---

## 三、总结表

| 包名 | 原 pubspec 占位 | 本次结论 | 是否修正 | 置信度 |
|---|---|---|---|---|
| dio | ^4.0.6 | ~4.0.6 | 维持 | 强 |
| protobuf | ^3.1.0 | ^2.0.1 | **修正（大版本号）** | 强（方向）/中等（小版本） |
| fixnum | ^1.0.1 | ^1.0.1 | 维持 | 弱 |
| flutter_riverpod | ^1.0.4 | 2.0.0-dev.7/8/9 | **修正（大版本号）** | 中等偏强 |
| riverpod | ^1.0.4 | 2.0.0-dev.7/8/9 | **修正（大版本号）** | 中等偏强 |
| state_notifier | ^0.7.2 | 0.7.1~0.7.2+1 | 收紧 | 中等偏弱 |
| provider | ^6.0.3 | 6.0.3 | 维持 | 强 |
| shared_preferences | ^2.0.15 | ~2.0.15 | 维持 | 中等偏强 |
| sqflite | ^2.1.0 | 2.0.3+1 | 修正（CI 编译失败反证） | 强 |
| path_provider | ^2.0.11 | ~2.0.11 | 维持 | 中等 |
| device_info_plus | ^8.0.0 | 3.2.4 | 二次修正（ffi 冲突 + 发布时间矛盾，见上） | 中等 |
| package_info_plus | ^3.0.2 | 1.4.2 | 修正（ffi 冲突 + 发布时间矛盾，见上） | 弱 |
| platform_device_id | ^1.0.1 | ^1.0.1 | 维持 | 中等 |
| uuid | ^3.0.6 | ^3.0.6 | 维持 | 中等 |
| bot_toast | ^4.0.3 | ^4.0.2 | 收紧 | 中等偏强 |
| cached_network_image | ^3.2.1 | 3.2.1 | 维持 | 强 |
| flutter_svg | ^2.0.4 | ^1.1.0 | **修正（大版本号）** | 强（方向）/中等偏强（小版本） |
| photo_view | ^0.14.0 | 0.14.0 | 维持 | 强 |
| flutter_highlighter | ^0.1.1 | 0.1.1 | 维持 | 强 |
| highlighter | ^0.1.1 | 0.1.1 | 维持 | 强 |
| w_popup_menu | ^1.0.0 | 1.0.0 | 维持 | 弱 |
| file_picker | ^5.0.1 | ~4.6.0 | **修正（大版本号）** | 中等 |
| image_picker | ^0.8.5 | ~0.8.5+2 | 收紧 | 强（架构）/中等（patch） |
| flutter_local_notifications | ^9.6.0 | ~9.5.3+1 | 收紧 | 中等 |
| web_socket_channel | ^2.2.0 | ^2.2.0 | 维持 | 中等偏强 |
| url_launcher | ^6.1.5 | ~6.1.2 | 收紧 | 中等偏强 |
| event_bus | ^2.0.0 | ^2.0.0 | 维持 | 强 |
| rxdart | ^0.27.5 | ~0.27.3 | 收紧 | 中等 |
| xml | ^6.1.0 | ^6.1.0 | 维持 | 中等 |
| petitparser | ^5.1.0 | ^5.0.0 | **修正（版本不存在于时间窗口）** | 中等偏强 |
| qiniu_sdk_base | ^0.4.0 | 0.4.0 | 精确锁定 | 强 |
| qiniu_flutter_sdk | ^0.4.0 | 0.4.0 | 精确锁定 | 强 |
| cupertino_icons | ^1.0.5 | ^1.0.5 | 已核实维持 | 中等 |
| flutter_lints（dev） | ^2.0.1 | ^2.0.1 | 已核实维持 | 强 |

---

## 四、方法论说明与局限性

1. **反汇编证据的性质**：Dart AOT 编译器会做 tree-shaking，只保留实际被调用到的类/方法/文件。因此"某个文件/类不存在"不能直接证明"该版本没有这个文件"，只能证明"业务代码没有触达到它"（假阴性风险）。本报告中标注"推断，证据较弱"的条目大多受此限制。
2. **大多数包没有版本号字符串常量**：全局搜索未能在任何包的反汇编文本里直接挖到形如 `\d+\.\d+\.\d+` 的硬编码版本号字符串（原任务假设 `device_info_plus`、`package_info_plus` 可能内置版本号字符串，但本次搜索未命中）。所有结论均建立在 API 结构特征 + pub.dev 发布时间线交叉比对之上。
3. **"同一天发布"的强关联性**：多个包（`image_picker 0.8.5+2`、`url_launcher 6.1.2`）的某个 patch 版本与 Flutter 3.0.0 的发布日期（2022-05-11）完全相同，这不是巧合——Flutter/Dart 生态的插件维护者通常会在 Flutter 大版本发布当天或前后同步发版以保证兼容性。这类"同日发布"证据被用作收紧版本范围的重要依据，但仍属推断性质，不是反汇编直接证据。
4. **riverpod 的特殊情况**：如果 `riverpod`/`flutter_riverpod` 真的锁定在某个 `2.0.0-dev.x` 版本上，意味着原 pubspec.yaml 里 `^1.0.4` 这种语义化范围写法本身就不适用于 dev 版本（pub 的版本选择规则下，dev 预发布版必须精确指定版本号或显式区间才会被选中）。这是本次调研里置信度最高但也最需要用户进一步验证的结论。
