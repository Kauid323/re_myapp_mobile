// lib/pages/launch.dart
//
// 1.0.12+13 新增文件，基于 Dart AOT 反汇编痕迹
// （out/asm/myapp_mobile/pages/launch.dart）重建，不是对原 APK 的逐字节还原。
//
// 反汇编证据：
// - `LaunchPage extends StatelessWidget`（class id 2381，const constructor）。
// - `build()` 里的真实结构（按反汇编调用顺序还原）：
//   1. 全屏背景图 `images/login/launch.png`（反汇编里能直接读到的路径字符串，
//      图片本身已从 1.0.12 APK 的 flutter_assets 里解出），`BoxFit` 字面量
//      引用了 `Obj!BoxFit`（具体取值反汇编常量池没展开，按视觉上"铺满屏幕"
//      的语义用 `BoxFit.cover`）。
//   2. 大标题 "兴趣社交"（objs.txt: `Obj!Text@8d4721`，36号、`FontWeight`
//      枚举值 0x6=w800、白色、letterSpacing 1）。
//   3. 两行副标题 "在这里你能遇见更多" / "遇见更多志趣相投的好友"
//      （`Obj!Text@8d46d1`/`Obj!Text@8d4681`，均 14号白色）。
//   4. 一个高 46、紫色圆角（`BoxDecoration@8d3251`）的按钮，文字 "加入我们"
//      （`Obj!Text@8d4631`，18号加粗，颜色 `0xff9074f4`——和全项目统一的品牌
//      紫色一致），点击后 `Navigator.push` 到 `LoginPage`。
//   5. 底部一行 "已经有账号了？"（灰色 `0xffc2c2c2`）+ `TextButton` "登录"
//      （白色），点击同样 push 到 `LoginPage`——反汇编里两个按钮的点击回调
//      都指向同一个返回 `Instance_LoginPage` 的匿名闭包，确认是同一个目标页。
// - 反汇编里全程用 `MediaQuery.of(context).size` 做了好几次基于屏幕宽高的
//   比例计算（背景图高度 = 屏宽/200*... 这类算式），这是"图片按屏幕宽度等比
//   缩放铺满"的常见写法，这里用 `MediaQuery` + `AspectRatio`/显式高度的组合
//   做语义等价实现，不保证逐像素还原反汇编里的具体浮点算式。
//
// 对应 `pages/my_home.dart` 的改动：`Global.token` 为空（未登录）时，根路由
// 从直接返回 `LoginPage` 改成了返回 `LaunchPage`——即未登录用户先看到这个
// 欢迎页，点击"加入我们"或"登录"才进登录页。

import 'package:flutter/material.dart';

import 'package:myapp_mobile/pages/login.dart';

class LaunchPage extends StatelessWidget {
  const LaunchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: <Widget>[
          // Stack(fit: StackFit.expand) 已经把没有 Positioned 的子项强制撑满整个
          // 屏幕，再给 Image.asset 显式传 height/width 纯属多余（且两套尺寸来源
          // 一旦不一致就会布局冲突），去掉显式尺寸，只靠 BoxFit.cover 铺满裁切。
          Image.asset(
            'images/login/launch.png',
            fit: BoxFit.cover,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  '兴趣社交',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '在这里你能遇见更多',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                const Text(
                  '遇见更多志趣相投的好友',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 24),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(23),
                    onTap: () => _goLogin(context),
                    child: Container(
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(23),
                      ),
                      child: const Text(
                        '加入我们',
                        style: TextStyle(
                          color: Color(0xff9074f4),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Text(
                      '已经有账号了？',
                      style: TextStyle(color: Color(0xffc2c2c2), fontSize: 14),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () => _goLogin(context),
                      child: const Text(
                        '登录',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _goLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
    );
  }
}
