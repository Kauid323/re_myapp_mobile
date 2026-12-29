import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/utils/utils.dart';

/// 公共头像 / 图片组件（对应反汇编 common/widget.dart）。
abstract class ChatWidgets {
  static const Map<String, String> _imageHeaders = <String, String>{
    'Referer': 'http://myapp.jwznb.com',
  };

  static Widget _avatar(String? avatarUrl, double size) {
    final String url = (avatarUrl == null || avatarUrl.isEmpty)
        ? 'https://chat-img.jwznb.com/FpUbWjatCCCAaU-MYq0xCzhbD1B0'
        : avatarUrl;
    // 按显示尺寸解码，避免把 640px 的原图整张解码进内存（进出页面时更省、更稳）。
    final int cacheSize =
        (size * WidgetsBinding.instance.window.devicePixelRatio).ceil();
    return CachedNetworkImage(
      imageUrl: url,
      width: size,
      height: size,
      fit: BoxFit.cover,
      memCacheWidth: cacheSize,
      memCacheHeight: cacheSize,
      httpHeaders: _imageHeaders,
      errorWidget: (BuildContext context, String url, dynamic error) =>
          Container(
        width: size,
        height: size,
        color: Colors.grey.shade200,
        child: Icon(Icons.person, size: size * 0.6),
      ),
      imageBuilder: (BuildContext context, ImageProvider<Object> provider) =>
          Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          image: DecorationImage(image: provider, fit: BoxFit.cover),
        ),
      ),
    );
  }

  /// 会话列表头像：[showDot] 为 true 时在左上角显示未读红点。
  static Widget buildAvatarWidget(
    String? avatarUrl, {
    bool showDot = false,
    double size = 40,
    String? id,
  }) {
    final Widget avatar = _avatarWithId(id, avatarUrl, size);
    if (!showDot) return avatar;
    return Stack(
      alignment: AlignmentDirectional.topStart,
      clipBehavior: Clip.hardEdge,
      children: <Widget>[
        avatar,
        Container(
          width: 9,
          height: 9,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFE93F33),
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  /// 按 id 取最新头像，缓存变化时自动重建；没有 id 时退回传入的 URL。
  static Widget _avatarWithId(String? id, String? avatarUrl, double size) {
    if (id == null || id.isEmpty) {
      return _avatar(avatarUrl, size);
    }
    return ValueListenableBuilder<String?>(
      valueListenable: Global.avatarNotifierOf(id),
      builder: (BuildContext context, String? cached, Widget? _) {
        return _avatar(cached ?? avatarUrl, size);
      },
    );
  }

  /// 指定大小的头像。
  static Widget buildAvatarWithSizeWidget(
    String? avatarUrl,
    double size, {
    String? id,
  }) {
    final String url = Utils.getAvatarWithDefalut(avatarUrl);
    if (id == null || id.isEmpty) {
      return _avatar(url, size);
    }
    return _avatarWithId(id, url, size);
  }

  /// 消息列表头像（左/右两侧共用）。
  static Widget buildAtAvatarWithSizeWidget(
    String? avatarUrl,
    double size, {
    String? id,
  }) {
    final String url = Utils.getAvatarWithDefalut(avatarUrl);
    if (id == null || id.isEmpty) {
      return _avatar(url, size);
    }
    return _avatarWithId(id, url, size);
  }

  /// 消息气泡里的图片：无边框、无圆角，宽度自适应（官方 `fitWidth`）。
  static Widget buildMessageImageWidget(
    String imageUrl, {
    VoidCallback? onTap,
    double? width,
  }) {
    if (imageUrl.isEmpty) return Container();
    final int cacheWidth =
        ((width ?? 200) * WidgetsBinding.instance.window.devicePixelRatio)
            .ceil();
    final Widget image = CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.fitWidth,
      memCacheWidth: cacheWidth,
      httpHeaders: _imageHeaders,
      errorWidget: (BuildContext context, String url, dynamic error) =>
          const SizedBox(
        width: 160,
        height: 120,
        child: Icon(Icons.broken_image),
      ),
    );
    if (onTap == null) return image;
    return GestureDetector(onTap: onTap, child: image);
  }
}
