# myapp_mobile_rebuilt —— 云湖(yhchat) 可编译重建工程

## 这是什么，不是什么

**这是**：基于
- `full.proto`（唯一允许参考的协议定义）
- `asm/myapp_mobile/` 下 57 个文件、约 14.8 万行 Dart AOT 反汇编文本
- `asm/` 下其余几十个依赖包的反汇编文本（仅用于确定依赖版本）
- 已明确授权读取的 `libapp.so` 文本化构建指纹（仅用于确认 Flutter/Dart 版本）

重建出的一个**完整、可编译的 Flutter 工程骨架**：`pubspec.yaml`、Android 工程
文件、`lib/` 下 57 个 `.dart` 文件（与原反汇编目录一一对应），语法合法、
import 闭环、没有发现遗留的空悬引用或重复类名（见下方"静态自检"一节）。

**这不是**：对原 APK 的逐字节/逐行还原。原因：

1. Dart AOT 编译会裁掉大量"看起来用不到"的代码，反汇编文本里很多类（比如
   `MessageItem`、`ContactGroup`）的方法体本身就是空的——不是我们没读全，是
   原始信息在编译阶段就已经不存在了。这部分按"调用方怎么用它"反推出合理实现，
   代码里都打了 `// TODO(rebuild): ...` 注明依据和不确定性。
2. 反汇编里能看到的是寄存器/栈帧操作，不是"这个 Map 的 key 叫什么"这种业务
   语义；网络层（`net/apis.dart`）明确证实：API 路径、HTTP method、走 JSON
   还是 protobuf 这三项有逐个核对的强证据，但大多数请求体具体字段名反汇编里
   没有留下任何痕迹，是按 `full.proto` 的消息定义 + 接口语义重建的。
3. UI 的像素级细节（间距、动画曲线、色阶表）反汇编里同样读不出来，按常见
   Material 实现补齐，不等于原 App 视觉效果。

## 目录结构

```
myapp_mobile_rebuilt/
├── pubspec.yaml          # 依赖版本已逐一调研核实，见 docs/DEPENDENCY_VERSIONS.md
├── analysis_options.yaml
├── android/              # 完整 Android 工程（包名 com.yhchat.app，minSdk 19 / targetSdk 31）
├── ios/                  # Info.plist / AppDelegate 已提供；Xcode 工程文件需在外部环境跑一次
│                         # `flutter create --platforms=ios .` 补全，见 docs/README_IOS_PROJECT.md
├── images/               # 12 张真实 PNG，已从原 APK（yunhu-1.0.4-3.apk）的
│                         # flutter_assets 里解出；真实路径是根级 images/（不带
│                         # assets/ 前缀），和代码注释里反查出的字面量路径一致。
├── test/                 # 空，未编写测试
├── docs/
│   ├── CONTRACT.md                —— 各重建子任务共同遵守的命名/架构约定，
│   │                                  记录了过程中发现的所有偏差和修正
│   └── DEPENDENCY_VERSIONS.md     —— 依赖版本调研的完整证据链
└── lib/                  # 57 个文件，对应原反汇编目录逐一重建，见下表
```

## lib/ 文件对照（原反汇编目录 → 重建产物，结构完全一致）

| 分类 | 文件 |
|---|---|
| 入口 | `main.dart`（原反汇编无对应独立文件，内容来自 `main.dart` 反汇编 + CONTRACT 第 8 节） |
| 协议 | `proto/` 下 11 个文件，手写实现 `full.proto` 全部 103 个 message/enum（含 `Any`），无遗漏 |
| 基础设施 | `common/`（4）、`utils/`（3）、`models/message.dart`、`ws/request_model.dart` |
| 网络层 | `net/apis.dart`，34 个接口全部实现 |
| 状态管理 | `provider/` 下 3 个文件（riverpod `StateNotifier` + `provider` `ChangeNotifier`） |
| 公共组件 | `component/` 下 3 个文件 |
| 页面 | `pages/` 下 23 个文件（contacts 5、dashboard 6、home 13、独立页面 4） |

## 已知的架构性偏差（有意为之，不是遗漏）

1. **`HomePage` 不是底部 Tab 容器**：反汇编 `home.dart` 完全没有
   `TabController`/`BottomNavigationBar` 痕迹，按证据做成了纯会话列表屏。
2. ~~**联系人模块有两个功能重叠的页面**~~：已在"尽量还原"复核阶段处理——
   `ContactGroupPage`（`contact_group.dart`，反汇编本身没有页面痕迹）现在是
   转发到 `ContactPage`（`mail_group_list.dart`，有完整反汇编证据）的薄包装，
   不再维护两份重复的网络请求/状态管理逻辑。
3. **消息收发走两条不同路径**：发消息是 `NetDio().sendMessage()`（REST +
   protobuf），收实时推送是 `WebsocketUtils` 广播 + `MessageListNotifier`
   自己解包 `PushMessage`；`WebsocketUtils.sendMessage(cmd, data)` 只用于
   登录/心跳控制帧，不发聊天消息。
4. **riverpod 锁定在 `2.0.0-dev.9`**：这是依赖版本调研里证据链最完整但也最
   反直觉的结论（反汇编里的参数组合只存在于这个 dev 预发布窗口）。如果外部
   构建环境拉取这个 dev 版本有困难，可以退回同期的 riverpod 1.x 稳定版
   试试——基础的 `StateNotifierProvider`/`ConsumerStatefulWidget` 用法两边
   兼容，但没有做过真实编译验证，降级前请自己跑一次 `flutter pub get`。

## 静态自检（已做，建议外部环境再跑一次工具链验证）

- 全部 57 个 `.dart` 文件：大括号配对为 0（无缺失/多余）。
- 全部 `package:myapp_mobile/...` 内部 import 均能解析到真实存在的文件，
  没有空悬引用。
- 跨文件 Widget 构造签名（`EndDrawer`、`InputMessageView`、`MessageListPage`、
  `PhotoPreviewPage` 等）已核对调用方和声明方的参数名、类型一致。
- **没有**在本地跑过 `flutter pub get` / `flutter analyze` / `flutter build`
  （环境限制：不能本地编译），这些步骤需要你在外部有完整 Flutter SDK 的环境
  里执行，可能还会暴露本次人工审查没发现的问题。

## 建议的下一步（外部环境）

```bash
flutter create --platforms=ios --org com.yhchat .   # 仅当需要 iOS 产物时执行一次
flutter pub get
flutter analyze                                      # 第一次大概率会报出若干需要微调的地方
flutter build apk --debug                            # 或 ios，先出一个能跑的包验证骨架
```

如果 `flutter analyze` 报出的问题集中在某几个文件，大概率是本次重建里标注
为"推断实现"的部分，对照文件内的 `// TODO(rebuild)` 注释定位即可。
