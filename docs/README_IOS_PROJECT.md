# iOS 工程说明

本工程手写提供了 `ios/Runner/Info.plist` 与 `AppDelegate.swift`，但 Xcode 的
`Runner.xcodeproj/project.pbxproj`、`Runner.xcworkspace`、`Podfile` 等文件是
由 `flutter create` 生成的带 UUID 索引的工程文件，手写极易出错且无法在当前
环境校验。

**在外部可运行 flutter 命令的环境中**，请执行一次：

```bash
flutter create --platforms=ios --org com.yunhu .
```

该命令只会补全/刷新 `ios/` 下的 Xcode 工程文件，不会覆盖本工程已经写好的
`lib/`、`pubspec.yaml`、`android/`。之后再执行 `flutter pub get` 与
`flutter build ios` 即可。

若只需要 Android 可编译产物，可忽略本说明，Android 工程文件已在
`android/` 下完整提供。
