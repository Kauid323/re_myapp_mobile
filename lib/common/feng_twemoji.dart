import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 云湖自定义表情（原 fengtwemoji 包）的本地资源映射。
const Map<String, String> kFengTwemojiCodes = <String, String>{
  '[.滑稽]': '1f92a',
  '[.喷嚏]': '1f927',
  '[.眉上扬]': '1f928',
  '[.崇拜]': '1f929',
  '[.思考]': '1f914',
  '[.书呆]': '1f913',
  '[.说谎]': '1f925',
  '[.笑滚]': '1f923',
  '[.喜笑颜开]': '1f970',
  '[.聚会笑脸]': '1f973',
  '[.融化]': '1fae0',
  '[.偷窥]': '1fae3',
  '[.斜嘴]': '1fae4',
  '[.OK]': '1f44c',
  '[.霸王龙]': '1f996',
  '[.猪头]': '1f437',
  '[.青蛙]': '1f438',
  '[.仓鼠]': '1f439',
  '[.狼]': '1f43a',
  '[.北极熊]️': '1f43b-200d-2744-fe0f',
  '[.熊]': '1f43b',
  '[.熊猫]': '1f43c',
  '[.猫]': '1f431',
  '[.鸡]': '1f425',
  '[.小鸡破壳]': '1f423',
  '[.小鸡]': '1f424',
  '[.龟]': '1f422',
  '[.热带鱼]': '1f420',
  '[.蜗牛]': '1f40c',
  '[.汉堡]': '1f354',
  '[.披萨]': '1f355',
  '[.米饭]': '1f35a',
  '[.面条]': '1f35c',
  '[.棒棒糖]': '1f36d',
  '[.鸡尾酒]': '1f378',
  '[.干杯]': '1f37b',
  '[.奶瓶]': '1f37c',
  '[.爆米花]': '1f37f',
  '[.礼物]': '1f381',
  '[.蛋糕]': '1f382',
  '[.彩带]': '1f389',
  '[.西红柿]': '1f345',
  '[.茄子]': '1f346',
  '[.葡萄]': '1f347',
  '[.西瓜]': '1f349',
  '[.橘子]': '1f34a',
  '[.柠檬]': '1f34b',
  '[.香蕉]': '1f34c',
  '[.菠萝]': '1f34d',
  '[.红苹果]': '1f34e',
  '[.青苹果]': '1f34f',
  '[.梨]': '1f350',
  '[.桃]': '1f351',
  '[.樱桃]': '1f352',
  '[.草莓]': '1f353',
  '[.上箭头️]': '2b06',
  '[.下箭头️]': '2b07',
  '[.左箭头]': '2b05',
  '[.右箭头️]': '27a1',
  '[.按键1]': '31-20e3',
  '[.按键2]': '32-20e3',
  '[.按键3]': '33-20e3',
  '[.按键4]': '34-20e3',
  '[.按键5]': '35-20e3',
  '[.按键6]': '36-20e3',
  '[.按键7]': '37-20e3',
  '[.按键8]': '38-20e3',
  '[.按键9]': '39-20e3',
};

/// 表情面板的显示顺序（与原版一致）。
const List<String> kFengTwemojiShortcodes = <String>[
  '[.滑稽]',
  '[.喷嚏]',
  '[.眉上扬]',
  '[.崇拜]',
  '[.思考]',
  '[.书呆]',
  '[.说谎]',
  '[.笑滚]',
  '[.喜笑颜开]',
  '[.聚会笑脸]',
  '[.融化]',
  '[.偷窥]',
  '[.斜嘴]',
  '[.OK]',
  '[.霸王龙]',
  '[.猪头]',
  '[.青蛙]',
  '[.仓鼠]',
  '[.狼]',
  '[.北极熊]️',
  '[.熊]',
  '[.熊猫]',
  '[.猫]',
  '[.鸡]',
  '[.小鸡破壳]',
  '[.小鸡]',
  '[.龟]',
  '[.热带鱼]',
  '[.蜗牛]',
  '[.汉堡]',
  '[.披萨]',
  '[.米饭]',
  '[.面条]',
  '[.棒棒糖]',
  '[.鸡尾酒]',
  '[.干杯]',
  '[.奶瓶]',
  '[.爆米花]',
  '[.礼物]',
  '[.蛋糕]',
  '[.彩带]',
  '[.西红柿]',
  '[.茄子]',
  '[.葡萄]',
  '[.西瓜]',
  '[.橘子]',
  '[.柠檬]',
  '[.香蕉]',
  '[.菠萝]',
  '[.红苹果]',
  '[.青苹果]',
  '[.梨]',
  '[.桃]',
  '[.樱桃]',
  '[.草莓]',
  '[.上箭头️]',
  '[.下箭头️]',
  '[.左箭头]',
  '[.右箭头️]',
  '[.按键1]',
  '[.按键2]',
  '[.按键3]',
  '[.按键4]',
  '[.按键5]',
  '[.按键6]',
  '[.按键7]',
  '[.按键8]',
  '[.按键9]',
];

final RegExp _shortcodePattern = RegExp(r'\[\.[^\]]+\]\uFE0F?');

/// 把一段文本拆成普通文本与表情的 [InlineSpan] 列表。
List<InlineSpan> fengTwemojiSpans(
  String text, {
  TextStyle? style,
  double emojiSize = 20,
}) {
  final List<InlineSpan> spans = <InlineSpan>[];
  int start = 0;
  for (final RegExpMatch match in _shortcodePattern.allMatches(text)) {
    String token = match.group(0)!;
    String? code = kFengTwemojiCodes[token];
    if (code == null && token.endsWith('\uFE0F')) {
      token = token.substring(0, token.length - 1);
      code = kFengTwemojiCodes[token];
    }
    if (code == null) continue;
    if (match.start > start) {
      spans.add(TextSpan(text: text.substring(start, match.start)));
    }
    spans.add(WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: SvgPicture.asset(
        'assets/emoji/svg/$code.svg',
        width: emojiSize,
        height: emojiSize,
      ),
    ));
    start = match.end;
  }
  if (start < text.length) {
    spans.add(TextSpan(text: text.substring(start)));
  }
  return spans;
}

/// 表情面板里的单个表情。
class FengTwemoji extends StatelessWidget {
  const FengTwemoji(this.name, {Key? key, this.size = 22}) : super(key: key);

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final String? code = kFengTwemojiCodes[name];
    if (code == null) {
      return SizedBox(width: size, height: size, child: Text(name));
    }
    return SvgPicture.asset(
      'assets/emoji/svg/$code.svg',
      width: size,
      height: size,
    );
  }
}

/// 普通文本（RichText），把 `[.xxx]` 短码渲染成 SVG 表情。
class FengTwemojiText extends StatelessWidget {
  const FengTwemojiText(
    this.text, {
    Key? key,
    this.style,
    this.emojiSize = 20,
    this.maxLines,
    this.overflow,
  }) : super(key: key);

  final String text;
  final TextStyle? style;
  final double emojiSize;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return RichText(
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
      text: TextSpan(
        style: style ?? const TextStyle(fontSize: 15),
        children: fengTwemojiSpans(text, style: style, emojiSize: emojiSize),
      ),
    );
  }
}

/// 可选中文本，把 `[.xxx]` 短码渲染成 SVG 表情。
class FengTwemojiSelectableText extends StatelessWidget {
  const FengTwemojiSelectableText(
    this.text, {
    Key? key,
    this.style,
    this.emojiSize = 20,
  }) : super(key: key);

  final String text;
  final TextStyle? style;
  final double emojiSize;

  @override
  Widget build(BuildContext context) {
    return SelectableText.rich(
      TextSpan(
        style: style ?? const TextStyle(fontSize: 15),
        children: fengTwemojiSpans(text, style: style, emojiSize: emojiSize),
      ),
    );
  }
}
