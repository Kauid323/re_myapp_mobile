// 本文件是基于 proto 协议定义、已落地真实文件（net/apis.dart、common/global.dart）
// 和 Dart AOT 反汇编痕迹（asm/myapp_mobile/pages/login.dart）重建的可编译实现，
// 不是对原 APK 的逐字节还原。反汇编注释/汇编片段均未照抄，只提取了：
// 类名（LoginPage/_LoginPageState/TimerWidget/EmailTimerWidgetState 等）、
// 方法名（_buildPhoneLoginView/_buildEmailLoginView/_buildForgetPasswordView/
// _buildEmailRegisterView/_buildCheckView/_buildLoginButton/_login/_emailLogin/
// _register/_forgetPasswordSubmit）、调用的 API（captchaLoginApi/emailLoginApi/
// emailRegisterApi/forgetPasswordApi/getVerifyCodeApi/getEmailVerifyCodeApi）、
// 反汇编里能直接读到的文案字符串（"欢迎登录"/"欢迎注册"/"请输入密码"/
// "手机号格式不正确"/"邮箱格式不正确"/"获取验证码"/"秒后重新获取"/
// "   15天内自动登录"/"密码错误"/"此邮箱已注册"/"邮箱注册成功"/"密码修改成功"/
// "请填写密码"），以及响应体里能确认的字段名（"code"/"msg"/"data"/"token"，
// code == 1 为成功，对应 proto `CodeStatus.CS_SUCCESS`）。具体布局细节、动画、
// 校验规则等反汇编里是寄存器/栈帧操作，已按语义重建为合法 Dart，不保证逐像素
// 还原。

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:myapp_mobile/common/constants_colors.dart';
import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/net/apis.dart';
import 'package:myapp_mobile/pages/my_home.dart';
import 'package:myapp_mobile/pages/webview.dart';
import 'package:myapp_mobile/utils/utils.dart';

/// 登录页：邮箱密码登录 + 手机验证码登录两种方式，外加邮箱注册 / 忘记密码。
///
/// 对应反汇编 `pages/login.dart` 里的 `class LoginPage extends StatefulWidget`
/// （class id 1314）。反汇编里没看到 `TabController`，而是 `_LoginPageState`
/// 内部按一个“当前视图”状态在 `_buildPhoneLoginView` / `_buildEmailLoginView` /
/// `_buildForgetPasswordView` / `_buildEmailRegisterView` 四个 builder 之间切换
/// （都是 `_LoginPageState` 的私有方法，互相之间用文字链接跳转，不是 Material
/// `TabBar`），这里按反汇编的真实结构重建，而不是按任务描述里泛泛的“Tab 切换”
/// 生造一个 TabController。
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

/// 登录页当前展示的视图。
enum _LoginViewMode {
  /// 手机号 + 验证码登录（反汇编 `_buildPhoneLoginView`）。
  phoneLogin,

  /// 邮箱 + 密码登录（反汇编 `_buildEmailLoginView`）。
  emailLogin,

  /// 邮箱注册（反汇编 `_buildEmailRegisterView`）。
  emailRegister,

  /// 忘记密码 / 重置密码（反汇编 `_buildForgetPasswordView`）。
  forgetPassword,
}

class _LoginPageState extends State<LoginPage> {
  _LoginViewMode _mode = _LoginViewMode.phoneLogin;

  /// “15 天内自动登录”勾选框，字符串“   15天内自动登录”是反汇编里的原文。
  /// 对应 [Global.saveToken] 的 `remember` 参数。
  bool _remember = true;

  /// 服务协议/隐私政策勾选框。反汇编 `_login()`/`_emailLogin()` 在校验手机号/
  /// 验证码（或邮箱/密码）之后、真正发起网络请求之前，有一步专门检查这个
  /// 布尔字段，没勾选会弹 "服务协议和隐私政策未勾选" 这个反汇编里能直接读到
  /// 的 toast 文案——之前的重建完全漏掉了这个字段和这一步校验。默认 false
  /// （必须手动勾选），比默认 true 更安全。
  bool _agreed = false;

  bool _submitting = false;

  // 手机号登录
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _mobileCodeController = TextEditingController();
  final GlobalKey<_TimerWidgetState> _twKey = GlobalKey<_TimerWidgetState>();

  // 邮箱登录
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // 邮箱注册
  final TextEditingController _registerEmailController =
      TextEditingController();
  final TextEditingController _registerCodeController =
      TextEditingController();
  final TextEditingController _registerPasswordController =
      TextEditingController();
  final GlobalKey<_EmailTimerWidgetState> _etwKeyRegister =
      GlobalKey<_EmailTimerWidgetState>();

  // 忘记密码
  final TextEditingController _forgetEmailController =
      TextEditingController();
  final TextEditingController _forgetCodeController = TextEditingController();
  final TextEditingController _forgetPasswordController =
      TextEditingController();
  final GlobalKey<_EmailTimerWidgetState> _etwKeyForget =
      GlobalKey<_EmailTimerWidgetState>();

  @override
  void dispose() {
    _mobileController.dispose();
    _mobileCodeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _registerEmailController.dispose();
    _registerCodeController.dispose();
    _registerPasswordController.dispose();
    _forgetEmailController.dispose();
    _forgetCodeController.dispose();
    _forgetPasswordController.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// 统一解析 `{code, msg, data: {...}}` 形状的 json 响应。
  /// 对应反汇编里反复出现的 "code" / "msg" / "data" / "token" 字段访问。
  Map<String, dynamic>? _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }

  Future<void> _onLoginSuccess(String token) async {
    await Global.saveToken(token, remember: _remember);
    if (!mounted) return;
    // 修正（2026-12-27，真实反馈）：之前这里用 `pushReplacement` 只替换掉
    // 登录页自己，根路由那个 `MyHomePage`（当时还停留在"未登录→LaunchPage"
    // 的状态）仍然留在导航栈最底层没被清掉——于是登录后的主界面上面多了一层
    // 可以 pop 的路由，顶栏凭空多出一个返回按钮，点一下就会弹出那个没刷新过
    // 的旧实例，表现为"返回键直接退回欢迎页"。和 `setting.dart` 里退出登录
    // 的收尾处理（`pushAndRemoveUntil` 清空整个导航栈回到 `MyHomePage`）保持
    // 对称写法，这里也改成清空整个栈，只留这一个新的 `MyHomePage`。
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const MyHomePage()),
      (Route<dynamic> route) => false,
    );
  }

  /// 手机验证码登录。对应反汇编 `_LoginPageState::_login`。
  Future<void> _login() async {
    final String mobile = _mobileController.text.trim();
    final String code = _mobileCodeController.text.trim();
    if (!Utils.isPhoneNumber(mobile)) {
      _toast('手机号格式不正确');
      return;
    }
    if (code.isEmpty) {
      _toast('请填写验证码');
      return;
    }
    // 反汇编 _login() 在这两步校验之后、发起网络请求之前，专门检查了
    // 协议勾选框，没勾选会弹这条能直接读到的 toast 文案。
    if (!_agreed) {
      _toast('服务协议和隐私政策未勾选');
      return;
    }
    setState(() => _submitting = true);
    try {
      final response = await NetDio.instance.captchaLoginApi(
        mobile: mobile,
        verifyCode: code,
      );
      final Map<String, dynamic>? body = _asMap(response.data);
      final int statusCode = (body?['code'] as num?)?.toInt() ?? -1;
      if (statusCode != 1) {
        _toast((body?['msg'] as String?) ?? '登录失败');
        return;
      }
      final Map<String, dynamic>? data = _asMap(body?['data']);
      final String? token = data?['token'] as String?;
      if (token == null || token.isEmpty) {
        _toast('登录失败：未获取到 token');
        return;
      }
      await _onLoginSuccess(token);
    } catch (e) {
      _toast('登录失败：$e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// 邮箱密码登录。对应反汇编 `_LoginPageState::_emailLogin`。
  Future<void> _emailLogin() async {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;
    if (!Utils.isEmailNumber(email)) {
      _toast('邮箱格式不正确');
      return;
    }
    if (password.isEmpty) {
      _toast('请输入密码');
      return;
    }
    if (!_agreed) {
      _toast('服务协议和隐私政策未勾选');
      return;
    }
    setState(() => _submitting = true);
    try {
      final response = await NetDio.instance.emailLoginApi(
        email: email,
        password: password,
      );
      final Map<String, dynamic>? body = _asMap(response.data);
      final int statusCode = (body?['code'] as num?)?.toInt() ?? -1;
      if (statusCode != 1) {
        // 反汇编里能直接读到的错误文案。
        _toast((body?['msg'] as String?) ?? '密码错误');
        return;
      }
      final Map<String, dynamic>? data = _asMap(body?['data']);
      final String? token = data?['token'] as String?;
      if (token == null || token.isEmpty) {
        _toast('登录失败：未获取到 token');
        return;
      }
      await _onLoginSuccess(token);
    } catch (e) {
      _toast('登录失败：$e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// 邮箱注册。对应反汇编 `_LoginPageState::_register`。
  Future<void> _register() async {
    final String email = _registerEmailController.text.trim();
    final String code = _registerCodeController.text.trim();
    final String password = _registerPasswordController.text;
    if (!Utils.isEmailNumber(email)) {
      _toast('邮箱格式不正确');
      return;
    }
    if (password.isEmpty) {
      _toast('请填写密码');
      return;
    }
    setState(() => _submitting = true);
    try {
      final response = await NetDio.instance.emailRegisterApi(
        email: email,
        password: password,
        verifyCode: code,
      );
      final Map<String, dynamic>? body = _asMap(response.data);
      final int statusCode = (body?['code'] as num?)?.toInt() ?? -1;
      if (statusCode != 1) {
        // "此邮箱已注册" 是反汇编里能直接读到的失败文案。
        _toast((body?['msg'] as String?) ?? '此邮箱已注册');
        return;
      }
      _toast('邮箱注册成功');
      if (!mounted) return;
      setState(() {
        _mode = _LoginViewMode.emailLogin;
        _emailController.text = email;
      });
    } catch (e) {
      _toast('注册失败：$e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// 忘记密码提交。对应反汇编 `_LoginPageState::_forgetPasswordSubmit`。
  Future<void> _forgetPasswordSubmit() async {
    final String email = _forgetEmailController.text.trim();
    final String code = _forgetCodeController.text.trim();
    final String password = _forgetPasswordController.text;
    if (!Utils.isEmailNumber(email)) {
      _toast('邮箱格式不正确');
      return;
    }
    if (password.isEmpty) {
      _toast('请填写密码');
      return;
    }
    setState(() => _submitting = true);
    try {
      final response = await NetDio.instance.forgetPasswordApi(
        email: email,
        password: password,
        verifyCode: code,
      );
      final Map<String, dynamic>? body = _asMap(response.data);
      final int statusCode = (body?['code'] as num?)?.toInt() ?? -1;
      if (statusCode != 1) {
        _toast((body?['msg'] as String?) ?? '密码修改失败');
        return;
      }
      _toast('密码修改成功');
      if (!mounted) return;
      setState(() {
        _mode = _LoginViewMode.emailLogin;
        _emailController.text = email;
      });
    } catch (e) {
      _toast('密码修改失败：$e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _requestMobileCode() async {
    final String mobile = _mobileController.text.trim();
    if (!Utils.isPhoneNumber(mobile)) {
      _toast('手机号格式不正确');
      return;
    }
    try {
      await NetDio.instance.getVerifyCodeApi(mobile: mobile);
      _twKey.currentState?.start();
    } catch (e) {
      _toast('获取验证码失败：$e');
    }
  }

  Future<void> _requestEmailCode(
    TextEditingController emailController,
    GlobalKey<_EmailTimerWidgetState> timerKey,
  ) async {
    final String email = emailController.text.trim();
    if (!Utils.isEmailNumber(email)) {
      _toast('邮箱格式不正确');
      return;
    }
    try {
      await NetDio.instance.getEmailVerifyCodeApi(email: email);
      timerKey.currentState?.start();
    } catch (e) {
      _toast('获取验证码失败：$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // 修正（2026-12-27，真实反馈 + 反汇编核实）：反汇编 `build()` 真实结构是
    // `Scaffold(body: GestureDetector(onTap: 收起键盘, child: Container(child:
    // SingleChildScrollView(child: _buildBody()))))`——没有 Center、没有
    // ConstrainedBox(maxWidth)、也没有 SafeArea/Padding 包裹（整个文件搜不到
    // 任何 Padding widget 分配）。之前加的 Center+ConstrainedBox(maxWidth:420)
    // 是凭空加的，导致在手机上整个表单显示成"居中卡片"而不是贴边铺满，已按
    // 证据去掉。
    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          // TODO(rebuild): 反汇编里具体每个输入框/按钮是靠自己的
          // `Container(margin: ...)` 留边距的（每个 `_buildXxxView` 内部都有
          // 一串 margin 各异的 Container 分配），不是靠这一层统一 Padding；
          // 具体每处的 margin 数值反汇编常量池没能逐一摊开核对，这里先用一个
          // 统一的 16 像素水平内边距顶上，不让输入框贴到屏幕边缘，比完全没有
          // 边距更接近真实观感；如果后续核实到具体数值不一致，再按证据调整。
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _buildBody(),
        ),
      ),
    );
  }

  /// 对应反汇编 `_LoginPageState::_buildBody`：按当前视图分发到各自的 builder。
  Widget _buildBody() {
    switch (_mode) {
      case _LoginViewMode.phoneLogin:
        return _buildPhoneLoginView();
      case _LoginViewMode.emailLogin:
        return _buildEmailLoginView();
      case _LoginViewMode.emailRegister:
        return _buildEmailRegisterView();
      case _LoginViewMode.forgetPassword:
        return _buildForgetPasswordView();
    }
  }

  Widget _buildTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    );
  }

  /// 手机验证码登录视图。对应反汇编 `_LoginPageState::_buildPhoneLoginView`。
  Widget _buildPhoneLoginView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildTitle('欢迎登录'),
        const SizedBox(height: 24),
        TextField(
          controller: _mobileController,
          keyboardType: TextInputType.phone,
          // 堆转储 Obj!InputDecoration@8c64f1 核实：真实字段是 hintText
          // "请输入手机号"（浅灰色 0xffa8a8aa 占位样式），不是 labelText。
          decoration: const InputDecoration(
            hintText: '请输入手机号',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _mobileCodeController,
                keyboardType: TextInputType.number,
                // 堆转储 Obj!InputDecoration@8c6421 核实：hintText "请输入短信验证码"。
                decoration: const InputDecoration(
                  hintText: '请输入短信验证码',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            _TimerWidget(key: _twKey, onPressed: _requestMobileCode),
          ],
        ),
        const SizedBox(height: 8),
        // 之前这两个元素是分开的（提示文案单独一行，"使用邮箱登录"链接挪到了
        // 登录按钮下面），但反汇编证据明确显示它们是同一个 Row 的两个子项
        // （mainAxisAlignment 是 start，紧贴在一起，不是分散对齐）：
        // "未注册手机验证后自动登录" 文案 + 紧跟着一个文案是"邮箱登录"
        // （objs.txt 里的真实字面量，不是"使用邮箱登录"）的 TextButton。
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            const Text(
              '未注册手机验证后自动登录',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () {
                setState(() => _mode = _LoginViewMode.emailLogin);
              },
              child: const Text('邮箱登录', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildCheckView(),
        const SizedBox(height: 24),
        _buildLoginButton('登录', _login),
      ],
    );
  }

  /// 邮箱密码登录视图。对应反汇编 `_LoginPageState::_buildEmailLoginView`。
  Widget _buildEmailLoginView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildTitle('欢迎登录'),
        const SizedBox(height: 24),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          // 堆转储 Obj!InputDecoration@8c6281 核实：hintText "请输入邮箱"。
          decoration: const InputDecoration(
            hintText: '请输入邮箱',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _passwordController,
          obscureText: true,
          // 堆转储 Obj!InputDecoration@8c60e1 核实：hintText "请输入密码"。
          decoration: const InputDecoration(
            hintText: '请输入密码',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        _buildCheckView(),
        const SizedBox(height: 24),
        _buildLoginButton('登录', _emailLogin),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSwitchLink('使用手机号登录', () {
              setState(() => _mode = _LoginViewMode.phoneLogin);
            }),
            Row(
              children: [
                _buildSwitchLink('注册账号', () {
                  setState(() => _mode = _LoginViewMode.emailRegister);
                }),
                const SizedBox(width: 12),
                _buildSwitchLink('忘记密码', () {
                  setState(() => _mode = _LoginViewMode.forgetPassword);
                }),
              ],
            ),
          ],
        ),
      ],
    );
  }

  /// 邮箱注册视图。对应反汇编 `_LoginPageState::_buildEmailRegisterView`。
  Widget _buildEmailRegisterView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildTitle('欢迎注册'),
        const SizedBox(height: 24),
        TextField(
          controller: _registerEmailController,
          keyboardType: TextInputType.emailAddress,
          // 堆转储 Obj!InputDecoration@8c6281 核实：hintText "请输入邮箱"。
          decoration: const InputDecoration(
            hintText: '请输入邮箱',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _registerCodeController,
                keyboardType: TextInputType.number,
                // 堆转储 Obj!InputDecoration@8c61b1 核实：hintText "请输入邮箱验证码"。
                decoration: const InputDecoration(
                  hintText: '请输入邮箱验证码',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            _EmailTimerWidget(
              key: _etwKeyRegister,
              onPressed: () =>
                  _requestEmailCode(_registerEmailController, _etwKeyRegister),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _registerPasswordController,
          obscureText: true,
          // 堆转储 Obj!InputDecoration@8c60e1 核实：hintText "请输入密码"。
          decoration: const InputDecoration(
            hintText: '请输入密码',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 24),
        _buildLoginButton('注册', _register, buttonText: '注册'),
        const SizedBox(height: 16),
        _buildSwitchLink('已有账号？去登录', () {
          setState(() => _mode = _LoginViewMode.emailLogin);
        }),
      ],
    );
  }

  /// 忘记密码视图。对应反汇编 `_LoginPageState::_buildForgetPasswordView`。
  Widget _buildForgetPasswordView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildTitle('找回密码'),
        const SizedBox(height: 24),
        TextField(
          controller: _forgetEmailController,
          keyboardType: TextInputType.emailAddress,
          // 堆转储 Obj!InputDecoration@8c6281 核实：hintText "请输入邮箱"。
          decoration: const InputDecoration(
            hintText: '请输入邮箱',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _forgetCodeController,
                keyboardType: TextInputType.number,
                // 堆转储 Obj!InputDecoration@8c61b1 核实：hintText "请输入邮箱验证码"。
                decoration: const InputDecoration(
                  hintText: '请输入邮箱验证码',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            _EmailTimerWidget(
              key: _etwKeyForget,
              onPressed: () =>
                  _requestEmailCode(_forgetEmailController, _etwKeyForget),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _forgetPasswordController,
          obscureText: true,
          // 堆转储 Obj!InputDecoration@8c6351 核实：hintText "请输入新密码"
          // （忘记密码视图的新密码字段，和登录/注册视图共用的"请输入密码"
          // 是不同的池化实例）。
          decoration: const InputDecoration(
            hintText: '请输入新密码',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 24),
        _buildLoginButton('提交', _forgetPasswordSubmit, buttonText: '提交'),
        const SizedBox(height: 16),
        _buildSwitchLink('返回登录', () {
          setState(() => _mode = _LoginViewMode.emailLogin);
        }),
      ],
    );
  }

  /// 1.0.12+13 新增：打开新增的 `WebViewCustom` 页面展示协议网页。
  void _openAgreementWebView({required String url, required String title}) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => WebViewCustom(url: url, title: title),
      ),
    );
  }

  /// 协议勾选 + 记住登录状态勾选，两行。对应反汇编 `_LoginPageState::
  /// _buildCheckView`：之前的实现只有"记住登录"这一行，而且用的是默认
  /// Material `Checkbox`——反汇编里这两行用的其实是同一种自定义实现：
  /// 根据对应布尔值用 `GestureDetector` 切换显示
  /// `images/login/login_check_true.png` / `login_check_false.png` 这两张
  /// 真实图片（已从原 APK 解出放在 `images/login/` 下），不是系统 Checkbox。
  /// 完整漏掉的第一行是"   我已阅读并同意《服务协议》和《隐私政策》"（两个
  /// 文案都是反汇编里直接读到的字面量），现在补上。
  Widget _buildCheckView() {
    Widget checkIcon(bool checked, VoidCallback onTap) {
      return GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 16,
          height: 16,
          child: Image.asset(
            checked
                ? 'images/login/login_check_true.png'
                : 'images/login/login_check_false.png',
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            checkIcon(_agreed, () => setState(() => _agreed = !_agreed)),
            const Text('   我已阅读并同意', style: TextStyle(fontSize: 14)),
            // 1.0.12+13 新增证据（out/asm/myapp_mobile/pages/webview.dart +
            // 新增的 pages/login.dart 里这两个 TextButton 的点击回调）：这两个
            // 按钮不再是空壳 no-op，点击后真的 Navigator.push 到新增的
            // WebViewCustom 页面，url/title 都是反汇编里直接读到的字面量。
            // 旧版本（1.0.4）这两个回调才是真·空壳（指向共享的
            // ConversionSink::close 桩函数），当时如实标注"没有可打开的目标"
            // 是对的，不是漏做。
            TextButton(
              onPressed: () => _openAgreementWebView(
                url: 'https://yunhu.jwzhd.com/support/agreement',
                title: '用户协议',
              ),
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              // 反汇编堆转储核实按钮可见文案 Obj!Text@8d3a51 = "用户协议"
              // （与 WebView 标题一致，原实现错写成"服务协议"）。
              child: const Text('用户协议', style: TextStyle(fontSize: 14)),
            ),
            const Text('和', style: TextStyle(fontSize: 14)),
            TextButton(
              onPressed: () => _openAgreementWebView(
                url: 'https://yunhu.jwzhd.com/support/privacy_policy',
                title: '隐私协议',
              ),
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              // 反汇编堆转储核实按钮可见文案 Obj!Text@8d3a01 = "隐私协议"
              // （原实现错写成"隐私政策"）。
              child: const Text('隐私协议', style: TextStyle(fontSize: 14)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            checkIcon(_remember, () => setState(() => _remember = !_remember)),
            const Text('   15天内自动登录', style: TextStyle(fontSize: 14)),
          ],
        ),
      ],
    );
  }

  /// 统一的登录/注册/提交按钮。对应反汇编 `_LoginPageState::_buildLoginButton`。
  Widget _buildLoginButton(
    String semanticLabel,
    Future<void> Function() onPressed, {
    String buttonText = '登录',
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          // dio/flutter 版本锁定在 3.0.x，ElevatedButton.styleFrom 此时还没有
          // backgroundColor 具名参数（该参数是 Flutter 3.3 才加入的，此前只有
          // primary/onPrimary），这里改用 primary。
          primary: ChatColors.primaryColorValue,
        ),
        onPressed: _submitting ? null : onPressed,
        child: _submitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(buttonText),
      ),
    );
  }

  Widget _buildSwitchLink(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
      ),
    );
  }
}

/// 手机号验证码倒计时按钮。
///
/// 对应反汇编里 `pages/login.dart` 顶层的 `static late GlobalKey<TimerWidgetState>
/// twKey` 字段——说明原代码里确有一个名为 `TimerWidget` / `TimerWidgetState` 的
/// 组件，这里按这个真实类名重建（加前导下划线是因为本文件把它作为内部实现细节，
/// 不对外导出；如果后续发现别的文件需要直接引用这两个类型，再去掉下划线导出）。
class _TimerWidget extends StatefulWidget {
  const _TimerWidget({super.key, required this.onPressed});

  final Future<void> Function() onPressed;

  @override
  State<_TimerWidget> createState() => _TimerWidgetState();
}

class _TimerWidgetState extends State<_TimerWidget> {
  static const int _totalSeconds = 60;
  int _remaining = 0;
  Timer? _timer;

  void start() {
    _timer?.cancel();
    setState(() => _remaining = _totalSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining <= 1) {
        timer.cancel();
        setState(() => _remaining = 0);
        return;
      }
      setState(() => _remaining -= 1);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool counting = _remaining > 0;
    return TextButton(
      // "获取验证码" / "秒后重新获取" 均是反汇编里能直接读到的原文。
      onPressed: counting ? null : widget.onPressed,
      child: Text(counting ? '$_remaining秒后重新获取' : '获取验证码'),
    );
  }
}

/// 邮箱验证码倒计时按钮，对应反汇编顶层的
/// `static late GlobalKey<EmailTimerWidgetState> etwKey` 字段。
class _EmailTimerWidget extends StatefulWidget {
  const _EmailTimerWidget({super.key, required this.onPressed});

  final Future<void> Function() onPressed;

  @override
  State<_EmailTimerWidget> createState() => _EmailTimerWidgetState();
}

class _EmailTimerWidgetState extends State<_EmailTimerWidget> {
  static const int _totalSeconds = 60;
  int _remaining = 0;
  Timer? _timer;

  void start() {
    _timer?.cancel();
    setState(() => _remaining = _totalSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining <= 1) {
        timer.cancel();
        setState(() => _remaining = 0);
        return;
      }
      setState(() => _remaining -= 1);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool counting = _remaining > 0;
    return TextButton(
      onPressed: counting ? null : widget.onPressed,
      child: Text(counting ? '$_remaining秒后重新获取' : '获取验证码'),
    );
  }
}
