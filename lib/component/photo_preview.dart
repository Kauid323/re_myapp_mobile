import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:bot_toast/bot_toast.dart';

/// 图片预览 / 缩放 / 多图滑动页面。
///
/// 对应反汇编 `component/photo_preview.dart` 中的 `PhotoPreview`
/// （`StatefulWidget`）/ `_PhotoPreviewState`。反汇编 `_PhotoPreviewState.build()` /
/// `initState()` 里能确认的真实证据：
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
///   （好几个 `Color` 字段引用同一个常量对象，大概率是没特意着色，复用的是同一个
///   透明色实例）+ `Stack`（`alignment: AlignmentDirectional...`、
///   `fit: StackFit...`）+ `Material`（`elevation: 0`、`clipBehavior`）。
/// - `PhotoViewGalleryPageOptions` 的 builder 闭包里会用 index 从 `widget` 的一个
///   列表字段取值，符合"多图预览，按 index 取图片地址/资源"的场景；`NetworkImage`
///   带了 `headers: {'Referer': 'http://myapp.jwznb.com'}`（两处反汇编文本都确认了
///   这个常量，新旧版本一致）。
///
/// TODO(rebuild): 反汇编里那个外层 `InkWell` 的 `onTap` 闭包，反编译工具把它的目标
/// 函数标注指向了另一个完全不相关的文件（旧版本指向
/// `pages/dashboard/edit_user_avatar.dart` 的 `_EditUserAvatarPageState.buildView`，
/// **新版本又指向了另一个不相关文件** `pages/home/end_drawer.dart` 的
/// `ConfirmDeleteFriendDialog.build`）。新旧两版反编译都把同一个位置指向了不同的
/// 无关文件，进一步证实这是 AOT 对"结构相同的匿名闭包"做代码去重后，反编译工具把
/// 符号关联错了的通病（CONTRACT.md 0.2 节提到的反汇编不可靠情况），**不能**当作
/// "点击这里真的会跳转去别的页面"的证据。这里继续按图片预览页最通用的交互习惯，把
/// `onTap` 实现成"点击空白区域关闭预览页"（`Navigator.of(context).maybePop()`）。
/// TODO(rebuild): `PhotoViewGalleryPageOptions` 的 `minScale` / `maxScale` 具体数值、
/// 以及 Hero 动画细节，反汇编里没能看到明确的数值常量，这里用 `photo_view` 包的常见
/// 默认缩放范围（`contained` ~ `covered * 3`），不是从反汇编直接还原的。
///
/// ## 1.0.12+13 新增内容（本次改动）
/// 新反汇编比旧版本多出约 959 行，完整比对后确认新增的是"长按图片 → 保存到相册"这一
/// 整条交互链路，证据链非常完整：
/// 1. 最外层 `InkWell` 新增了 `onLongPress` 回调（旧版本没有这个字段），调用
///    `showCupertinoModalPopup` 弹出一个 `CupertinoActionSheet`。
/// 2. `CupertinoActionSheet.actions` 是两个 `CupertinoActionSheetAction`：
///    第一个文案是 `"保存图片"`（堆转储 `objs.txt` 里 `Obj!Text@8d4951` 直接确认），
///    点击后触发下面第 3 点的保存流程；第二个文案是 `"取消"`
///    （`Obj!Text@8d4901` 确认），点击后只调用 `Navigator.pop`（关闭弹层，不做任何
///    事）。
/// 3. 保存流程（反汇编 `async_op`，证据非常具体）：
///    - 用当前图片 URL 按 `.` 切分取最后一段作为"扩展名"；
///    - `path_provider` 的 `getTemporaryDirectory()` 拿临时目录，拼出
///      `"<临时目录>/temp.<扩展名>"` 作为本地落地路径；
///    - 用 `package:dio` 的 `createDio()`（独立的裸 `Dio` 实例，不是
///      `lib/net/apis.dart` 里 `NetDio` 的 `dio`/`dioProto`）调用
///      `.download(url, tempPath, options: Options(headers: {'Referer':
///      'http://myapp.jwznb.com'}))`（和图片加载用的是同一个 Referer 常量）；
///    - 下载完成后调用 `package:image_gallery_saver` 的
///      `ImageGallerySaver.saveFile(tempPath)`，返回值是一个 Map，取其
///      `'isSuccess'` 键判断是否成功（字符串字面量 `"isSuccess"` 反汇编里能直接读到）；
///    - **成功**时：先 `Navigator.pop`（关闭弹层），再用 `bot_toast` 的
///      `BotToast.showText('保存成功')`；
///    - **失败**时：**没有** `Navigator.pop`，直接 `BotToast.showText('保存失败，
///      请稍后重试')`（这两条中文字符串都是反汇编里的真实字面量，不是推断）。
///      失败时不关闭弹层这一点在反汇编的分支跳转里很明确（成功分支里 `pop()` 和
///      toast 之间有代码，失败分支直接跳过 `pop()` 那段代码），虽然从交互体验上看
///      有点奇怪，但这是忠实于反汇编控制流的还原，没有按"更合理"的想法去改写。
/// 4. 本工程此前没有 `image_gallery_saver` 依赖，已经在 `pubspec.yaml` 里新增
///    （具体版本号未能从反汇编确认，按构建年代窗口选的 `^1.7.1`，已在 pubspec 里
///    单独打了 TODO 说明）。
/// 5. TODO(rebuild): 反汇编里**没有**看到任何存储权限请求（`permission_handler` 之类）
///    的调用痕迹——`image_gallery_saver` 包内部在 Android 侧可能自己处理了权限，也
///    可能是反编译只截取了这一个文件、权限请求逻辑在别处。这里没有额外加
///    `permission_handler` 调用，保持和反汇编证据一致；如果实机测试发现缺权限导致
///    保存失败，需要结合其它文件的证据补充。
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
  /// 下载/预览图片统一带的请求头，反汇编里两处（`build()` 里的 `NetworkImage` 和
  /// 保存流程里的 `dio.download`）用的是同一个字符串常量。
  static const Map<String, String> _imageHeaders = <String, String>{
    'Referer': 'http://myapp.jwznb.com',
  };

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

  /// 长按图片时弹出的保存确认弹层。
  ///
  /// 对应反汇编里 `showCupertinoModalPopup` + `CupertinoActionSheet`（见类注释
  /// "1.0.12+13 新增内容"第 1、2 点）。
  void _showSaveActionSheet(BuildContext context) {
    final String currentUrl = widget.imageUrls[_currentIndex];
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return CupertinoActionSheet(
          actions: <Widget>[
            CupertinoActionSheetAction(
              onPressed: () => _saveImage(sheetContext, currentUrl),
              child: const Text('保存图片'),
            ),
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: const Text('取消'),
            ),
          ],
        );
      },
    );
  }

  /// 把当前图片下载到临时目录后保存到系统相册。
  ///
  /// 对应反汇编里的 `async_op`（见类注释"1.0.12+13 新增内容"第 3 点）：
  /// 取 URL 最后一段 `.` 后的内容作为扩展名 → 临时目录下 `temp.<扩展名>` →
  /// 独立的 `Dio()`（不是 `NetDio`）下载到本地 → `ImageGallerySaver.saveFile` →
  /// 按 `isSuccess` 分支处理成功/失败的弹层关闭和提示文案。
  Future<void> _saveImage(BuildContext sheetContext, String url) async {
    // TODO(rebuild): 反汇编里"取扩展名"那一步具体调用的是哪个 String 方法（文本
    // 里只看到一次不可读的 UnlinkedCall）未能确认方法名，这里用语义等价的
    // `url.split('.').last`。
    final String extension = url.contains('.') ? url.split('.').last : 'jpg';
    final Directory tempDir = await getTemporaryDirectory();
    final String tempPath = '${tempDir.path}/temp.$extension';

    final Dio dio = Dio();
    await dio.download(
      url,
      tempPath,
      options: Options(headers: _imageHeaders),
    );

    final dynamic result = await ImageGallerySaver.saveFile(tempPath);
    final bool isSuccess =
        result is Map && result['isSuccess'] == true;

    if (isSuccess) {
      // 成功分支：反汇编里是先关闭弹层，再弹 toast。
      // 注意：`BuildContext.mounted` 是 Flutter 3.7 才加的 getter，这个工程
      // 编译目标是 3.0.1，用不了；改用 `_PhotoPreviewState` 自己的
      // `State.mounted`，语义等价（判断宿主 State 是否还在树里）。
      if (mounted) {
        Navigator.of(sheetContext).pop();
      }
      BotToast.showText(text: '保存成功');
    } else {
      // TODO(rebuild): 失败分支反汇编里确实没有调用 Navigator.pop，按证据保留
      // "失败时不关闭弹层"这个和直觉不太一致的行为，见类注释说明。
      BotToast.showText(text: '保存失败，请稍后重试');
    }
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
            // 1.0.12+13 新增：长按弹出"保存图片/取消"操作表，见类注释。
            onLongPress: () => _showSaveActionSheet(context),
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
                      headers: _imageHeaders,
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
