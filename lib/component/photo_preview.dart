import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

/// 图片预览 / 缩放 / 多图滑动页面。
///
/// 对应反汇编 `component/photo_preview.dart` 中的 `PhotoPreview`
/// （`StatefulWidget`）/ `_PhotoPreviewState`（class id 1863）。反汇编
/// `_PhotoPreviewState.build()` / `initState()` 里能确认的真实证据：
/// - `initState()` 对 `widget` 的一个字段做了非空检查（否则直接返回，不做任何事），
///   对应"必须传入图片列表/初始 index 之类的必要参数"的防御性写法。
/// - `build()` 里用了 `PageController`（`keepPage: true`、`viewportFraction: 1.0`，
///   `initialPage` 来自 `widget` 的一个字段）和一个独立的 `ScrollController`。
/// - 核心组件分配的是 `PhotoViewGallery`（看偏移量和字段数量，和 `photo_view` 包
///   `PhotoViewGallery.builder` 的构造参数对得上：`itemCount`／`builder`／
///   `backgroundDecoration`／几个 `bool` 标志／`pageController`／`onPageChanged`／
///   `scrollPhysics: BouncingScrollPhysics`／`scrollDirection: Axis.horizontal`，
///   `pubspec.yaml` 里也已经声明了 `photo_view` 依赖），说明原页面确实是用
///   `photo_view` 包做的多图横滑预览，和委托任务描述里的推断一致。
/// - `onPageChanged` 对应的闭包里调用了 `setState`，把新的 index 存进了一个字段——
///   对应"当前第几张"的状态，这里命名为 `_currentIndex`。
/// - 最外层套了一层 `Container`（`padding` / `color`）+ `InkWell`
///   （`highlightShape: BoxShape.circle`，好几个 `Color` 字段引用同一个常量对象，
///   大概率是没特意着色，复用的是同一个透明色实例）+ `Stack`
///   （`alignment: AlignmentDirectional...`、`fit: StackFit...`）+ `Material`
///   （`elevation: 0`、`clipBehavior`）。
/// - `PhotoViewGalleryPageOptions` 的 builder 闭包里会用 index 从 `widget` 的一个
///   列表字段取值，符合"多图预览，按 index 取图片地址/资源"的场景。
///
/// TODO(rebuild): 反汇编里那个外层 `InkWell` 的 `onTap` 闭包，反编译工具把它的目标
/// 函数标注指向了另一个完全不相关的文件
/// `pages/dashboard/edit_user_avatar.dart` 的 `_EditUserAvatarPageState.buildView`。
/// 这明显是 AOT 编译对"结构相同的匿名闭包"做代码去重后，反编译工具把符号关联错了
/// （禁止照抄语法一节里提到反汇编本身就可能不可靠），**不能**当作"点击这里真的会跳
/// 转去编辑头像页"的证据。这里按图片预览页最通用的交互习惯，把它实现成"点击空白区域
/// 关闭预览页"（`Navigator.of(context).maybePop()`），如果以后有更确凿的证据证明
/// 原始行为不是这样，需要替换这部分。
/// TODO(rebuild): `PhotoViewGalleryPageOptions` 的 `minScale` / `maxScale` 具体数值、
/// 以及 Hero 动画细节，反汇编里没能看到明确的数值常量，这里用 `photo_view` 包的常见
/// 默认缩放范围（`contained` ~ `covered * 3`），不是从反汇编直接还原的。
class PhotoPreviewPage extends StatefulWidget {
  const PhotoPreviewPage({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
    this.heroTagBuilder,
  });

  /// 待预览的图片 URL 列表，支持多图横滑。
  final List<String> imageUrls;

  /// 初始显示第几张（从 0 开始），对应反汇编里 `PageController.initialPage`
  /// 取自 `widget` 字段的那个值。
  final int initialIndex;

  /// 可选：为每张图片生成 Hero 动画 tag（例如从消息气泡缩略图飞入大图预览）。
  final String Function(int index)? heroTagBuilder;

  @override
  State<PhotoPreviewPage> createState() => _PhotoPreviewState();
}

class _PhotoPreviewState extends State<PhotoPreviewPage> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    // 对应反汇编 initState() 里对必要字段的非空检查：imageUrls 不传或传空列表时，
    // 不做滑动相关的初始化，直接用 0 做兜底，避免 PageController 越界。
    _currentIndex =
        widget.imageUrls.isEmpty ? 0 : widget.initialIndex.clamp(0, widget.imageUrls.length - 1);
    _pageController = PageController(
      initialPage: _currentIndex,
      keepPage: true,
      viewportFraction: 1.0,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrls.isEmpty) {
      // TODO(rebuild): 反汇编里空列表场景具体展示什么未能还原，这里给一个最小可用的
      // 空态兜底，避免整页崩掉。
      return const Material(
        color: Colors.black,
        child: Center(
          child: Text(
            '没有可预览的图片',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return Material(
      type: MaterialType.canvas,
      color: Colors.black,
      elevation: 0,
      clipBehavior: Clip.hardEdge,
      child: Stack(
        alignment: AlignmentDirectional.bottomCenter,
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: <Widget>[
          InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            // InkWell 不暴露 highlightShape（内部固定为 BoxShape.rectangle），去掉。
            highlightColor: Colors.transparent,
            splashColor: Colors.transparent,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            enableFeedback: true,
            child: Container(
              padding: EdgeInsets.zero,
              color: Colors.black,
              child: PhotoViewGallery.builder(
                itemCount: widget.imageUrls.length,
                pageController: _pageController,
                backgroundDecoration: const BoxDecoration(color: Colors.black),
                scrollPhysics: const BouncingScrollPhysics(),
                scrollDirection: Axis.horizontal,
                onPageChanged: (int index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                builder: (BuildContext context, int index) {
                  final String url = widget.imageUrls[index];
                  return PhotoViewGalleryPageOptions(
                    imageProvider: NetworkImage(
                      url,
                      headers: const <String, String>{
                        'Referer': 'http://myapp.jwznb.com',
                      },
                    ),
                    heroAttributes: widget.heroTagBuilder == null
                        ? null
                        : PhotoViewHeroAttributes(
                            tag: widget.heroTagBuilder!(index),
                          ),
                    minScale: PhotoViewComputedScale.contained,
                    maxScale: PhotoViewComputedScale.covered * 3,
                    initialScale: PhotoViewComputedScale.contained,
                  );
                },
              ),
            ),
          ),
          if (widget.imageUrls.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                '${_currentIndex + 1}/${widget.imageUrls.length}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}
