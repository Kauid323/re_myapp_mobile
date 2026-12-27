import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:myapp_mobile/utils/utils.dart';

/// 公共小组件集合。
///
/// 对应反汇编 `common/widget.dart` 中出现的几个 `static _ build*Widget()` 方法。
/// 这次按要求把 `buildAvatarWidget` 的完整字节码摊开读了一遍（不止看方法名），
/// 下面每个方法的注释里都写清楚了哪些是从反汇编精确数值还原的、哪些是推断的。
abstract class ChatWidgets {
  /// 默认大小（40）的头像组件。
  ///
  /// **这次完整追了 `buildAvatarWidget` 的字节码**，发现它比"单张圆形
  /// 头像图"复杂：
  /// 1. 头像图本身用的是 `CachedNetworkImage`，`width`/`height` 都是常量
  ///    `40`（反汇编里直接能看到 `40.000000` 字面量），`url` 为空字符串
  ///    `""` 时会替换成反汇编里那个默认头像直链
  ///    `https://chat-img.jwznb.com/FpUbWjatCCCAaU-MYq0xCzhbD1B0`
  ///    （和 `Utils.getAvatarWithDefalut` 里的是同一个字符串常量，但这里
  ///    判断的是"是否为空字符串"而不是"是否为 null"，和 `Utils` 里的
  ///    判断方式不完全一样，原样保留）。
  /// 2. 头像右下角还叠了一个 **9x9 的小圆点**（反汇编里 `height`/`width`
  ///    都是字面量 `9`），颜色是精确还原出来的 `Color(0xFFE93F33)`
  ///    （机器码：`mov x0,#0x3f33; movk x0,#0xffe9,lsl #16`），
  ///    `margin` 是 `EdgeInsets.only(bottom: 2)`，`decoration` 里同时设置
  ///    了 `shape: BoxShape.circle` 和 `borderRadius: BorderRadius.circular(5)`
  ///    （这两个在 Flutter 里同时设置时 `shape` 生效、`borderRadius` 被
  ///    忽略，但原始机器码确实两个字段都赋值了，这里原样保留，不做"修正"）。
  /// 两部分用一个 2 元素的 Widget 数组组合（反汇编里能看到
  /// `_GrowableList._growToNextCapacity` 扩容到能放 2 个元素），结合常见写法
  /// 判断容器是 `Stack`。
  ///
  /// TODO(rebuild): 小圆点具体业务含义（在线/未读/VIP？）反汇编未给出判断条件，
  /// 无条件构建；`BoxFit` 具体取值同样没读出来，用了默认值。
  /// httpHeaders 已确认：`user_detail.dart`/`contacts_detail.dart`/
  /// `chat_record.dart` 三个独立文件的反汇编都记录了同一条 `Referer:
  /// http://myapp.jwznb.com`，已加到下面的 CachedNetworkImage 调用里。
  static Widget buildAvatarWidget(
    String? avatarUrl, {
    double size = 40,
    bool showCornerDot = true,
  }) {
    final String url = (avatarUrl == null || avatarUrl.isEmpty)
        ? Utils.getAvatarWithDefalut(avatarUrl)
        : avatarUrl;
    final Widget image = ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        httpHeaders: const <String, String>{
          'Referer': 'http://myapp.jwznb.com',
        },
        errorWidget: (BuildContext context, String url, dynamic error) =>
            Icon(Icons.person, size: size),
      ),
    );
    if (!showCornerDot) {
      return image;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        image,
        Positioned(
          right: 0,
          bottom: 2,
          child: Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: Color(0xFFE93F33),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  /// 指定大小的圆形头像组件；[avatarUrl] 为空时使用
  /// [Utils.getAvatarWithDefalut] 返回的默认头像。
  static Widget buildAvatarWithSizeWidget(String? avatarUrl, double size) {
    final String url = Utils.getAvatarWithDefalut(avatarUrl);
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        httpHeaders: const <String, String>{
          'Referer': 'http://myapp.jwznb.com',
        },
        placeholder: (BuildContext context, String url) => SizedBox(
          width: size,
          height: size,
          child: const Center(
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
        errorWidget: (BuildContext context, String url, dynamic error) =>
            Icon(Icons.person, size: size),
      ),
    );
  }

  /// “@某人”场景里用的小号头像，右下角可叠加一个小角标（由调用方传入）。
  ///
  /// TODO(rebuild): 反汇编 `buildAtAvatarWithSizeWidget` 的具体角标样式
  /// （大小/颜色/图标）未能还原，这里只搭了一个"头像 + 右下角 Positioned
  /// 角标"的骨架，角标内容交给调用方决定。
  static Widget buildAtAvatarWithSizeWidget(
    String? avatarUrl,
    double size, {
    Widget? badge,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        buildAvatarWithSizeWidget(avatarUrl, size),
        if (badge != null) Positioned(right: -2, bottom: -2, child: badge),
      ],
    );
  }

  /// 消息气泡里的图片内容组件：负责加载/占位/失败态展示，点击交互
  /// （比如打开大图预览）由调用方通过 [onTap] 传入。
  static Widget buildMessageImageWidget(
    String imageUrl, {
    double maxWidth = 200,
    double maxHeight = 200,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          width: maxWidth,
          height: maxHeight,
          httpHeaders: const <String, String>{
            'Referer': 'http://myapp.jwznb.com',
          },
          placeholder: (BuildContext context, String url) => SizedBox(
            width: maxWidth,
            height: maxHeight,
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          errorWidget: (BuildContext context, String url, dynamic error) =>
              SizedBox(
            width: maxWidth,
            height: maxHeight,
            child: const Icon(Icons.broken_image),
          ),
        ),
      ),
    );
  }
}
