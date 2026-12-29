import 'dart:async';
import 'dart:ui' show TimingsCallback;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

/// 只在这个编译开关打开时启用（CI 用 --dart-define=PERF_DIAG=true 构建诊断包）。
const bool kEnablePerfDiag = bool.fromEnvironment('PERF_DIAG');

/// 临时性能诊断：统计全程帧耗时（UI 构建 / GPU 光栅化），
/// 在页面顶部显示最差值，点击复制统计、长按清零。诊断完成后应移除。
class PerfDiag {
  PerfDiag._();

  static final PerfDiag instance = PerfDiag._();

  /// 60fps 下一帧预算约 16.7ms。
  static const int _budgetUs = 16667;

  /// 严重掉帧阈值（约两帧）。
  static const int _severeUs = 33333;

  /// 启动后前几秒的帧（初始化、首屏图片解码）不计入，避免误导。
  static const Duration _skipAfterStart = Duration(seconds: 3);

  DateTime _startedAt = DateTime.now();

  int frames = 0;
  int uiSlow = 0;
  int gpuSlow = 0;
  int uiSevere = 0;
  int gpuSevere = 0;
  int uiWorstUs = 0;
  int gpuWorstUs = 0;

  void reset() {
    _startedAt = DateTime.now();
    frames = 0;
    uiSlow = 0;
    gpuSlow = 0;
    uiSevere = 0;
    gpuSevere = 0;
    uiWorstUs = 0;
    gpuWorstUs = 0;
  }

  void add(List<FrameTiming> timings) {
    if (DateTime.now().difference(_startedAt) < _skipAfterStart) return;
    for (final FrameTiming t in timings) {
      final int ui = t.buildDuration.inMicroseconds;
      final int gpu = t.rasterDuration.inMicroseconds;
      frames++;
      if (ui > uiWorstUs) uiWorstUs = ui;
      if (gpu > gpuWorstUs) gpuWorstUs = gpu;
      if (ui > _budgetUs) uiSlow++;
      if (gpu > _budgetUs) gpuSlow++;
      if (ui > _severeUs) uiSevere++;
      if (gpu > _severeUs) gpuSevere++;
    }
  }

  String summary() {
    String ms(int us) => (us / 1000).toStringAsFixed(1);
    return 'PerfDiag 帧数 $frames\n'
        'UI构建最差 ${ms(uiWorstUs)}ms，GPU光栅最差 ${ms(gpuWorstUs)}ms\n'
        '超过16.7ms：UI $uiSlow 帧，GPU $gpuSlow 帧\n'
        '超过33.3ms：UI $uiSevere 帧，GPU $gpuSevere 帧';
  }
}

/// 把诊断条挂在所有页面之上。
class PerfDiagOverlay extends StatefulWidget {
  const PerfDiagOverlay({Key? key, required this.child}) : super(key: key);

  final Widget child;

  @override
  State<PerfDiagOverlay> createState() => _PerfDiagOverlayState();
}

class _PerfDiagOverlayState extends State<PerfDiagOverlay> {
  Timer? _refreshTimer;
  Timer? _flashTimer;
  late final TimingsCallback _timingsCallback = PerfDiag.instance.add;
  String _text = '帧诊断启动中…';

  @override
  void initState() {
    super.initState();
    PerfDiag.instance.reset();
    SchedulerBinding.instance.addTimingsCallback(_timingsCallback);
    _refreshTimer =
        Timer.periodic(const Duration(milliseconds: 500), (_) => _refresh());
  }

  void _refresh() {
    if (!mounted) return;
    final PerfDiag d = PerfDiag.instance;
    String ms(int us) => (us / 1000).toStringAsFixed(0);
    setState(() {
      _text = '帧${d.frames}｜UI最差${ms(d.uiWorstUs)}ms GPU最差${ms(d.gpuWorstUs)}ms\n'
          '>16.7ms UI${d.uiSlow} GPU${d.gpuSlow}｜点此复制';
    });
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: PerfDiag.instance.summary()));
    if (!mounted) return;
    setState(() => _text = '已复制到剪贴板');
    _flashTimer?.cancel();
    _flashTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) _refresh();
    });
  }

  void _reset() {
    PerfDiag.instance.reset();
    _refresh();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _flashTimer?.cancel();
    SchedulerBinding.instance.removeTimingsCallback(_timingsCallback);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        widget.child,
        Positioned(
          top: 0,
          left: 56,
          right: 56,
          child: SafeArea(
            bottom: false,
            child: Center(
              child: GestureDetector(
                onTap: _copy,
                onLongPress: _reset,
                child: Container(
                  margin: const EdgeInsets.only(top: 2),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xCC000000),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      height: 1.25,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
