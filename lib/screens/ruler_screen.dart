import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ruler_config.dart';
import '../widgets/ruler_painter.dart';
import '../widgets/measurement_label.dart';

/// 尺子主页面。
///
/// - 左半屏：公制刻度（厘米/毫米）
/// - 右半屏：英制刻度（英寸/分数英寸）
/// - 上下滑动调整起始偏移
/// - 右上角齿轮按钮打开校准对话框
class RulerScreen extends StatefulWidget {
  const RulerScreen({super.key});

  @override
  State<RulerScreen> createState() => _RulerScreenState();
}

class _RulerScreenState extends State<RulerScreen> {
  RulerConfig _config = RulerConfig();

  // 拖拽起始点（用于计算增量偏移）
  double? _dragStartY;
  double _dragStartOffset = 0.0;

  @override
  void initState() {
    super.initState();
    // 锁定竖屏，若需要横屏支持可去掉此行
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _loadCalibration();
  }

  // ── SharedPreferences 读写 ────────────────────

  Future<void> _loadCalibration() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getDouble('pixels_per_cm');
    if (saved != null && saved > 10) {
      setState(() {
        _config = _config.copyWith(pixelsPerCm: saved);
      });
    }
  }

  Future<void> _saveCalibration(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('pixels_per_cm', value);
    setState(() {
      _config = _config.copyWith(pixelsPerCm: value);
    });
  }

  // ── 手势处理 ─────────────────────────────────

  void _onPanStart(DragStartDetails details) {
    _dragStartY = details.localPosition.dy;
    _dragStartOffset = _config.offsetPx;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_dragStartY == null) return;
    final delta = details.localPosition.dy - _dragStartY!;
    setState(() {
      _config = _config.copyWith(offsetPx: _dragStartOffset + delta);
    });
  }

  void _onPanEnd(DragEndDetails _) {
    _dragStartY = null;
  }

  // 双击重置偏移到 0
  void _onDoubleTap() {
    setState(() {
      _config = _config.copyWith(offsetPx: 0.0);
    });
  }

  // ── 校准对话框 ────────────────────────────────

  void _showCalibrationDialog() {
    double tempValue = _config.pixelsPerCm;

    showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF222222),
          title: const Text('校准尺子', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '将真实尺子贴在屏幕左侧，\n调整滑块使尺子刻度与屏幕刻度对齐。',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Text(
                '1 cm = ${tempValue.toStringAsFixed(2)} 逻辑像素',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
              Slider(
                value: tempValue,
                min: 20,
                max: 80,
                divisions: 600,
                label: tempValue.toStringAsFixed(2),
                activeColor: Colors.white,
                inactiveColor: Colors.white24,
                onChanged: (v) => setDialogState(() => tempValue = v),
              ),
              // 校准预览：显示 5cm 标记所在位置
              Text(
                '5 cm 刻度线位于屏幕 ${(tempValue * 5).toStringAsFixed(0)} 逻辑像素处',
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消', style: TextStyle(color: Colors.white54)),
            ),
            TextButton(
              onPressed: () {
                _saveCalibration(tempValue);
                Navigator.pop(context);
              },
              child: const Text('保存', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ── 构建 UI ───────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        onDoubleTap: _onDoubleTap,
        child: Stack(
          children: [
            // ── 尺子主体 ──────────────────────────
            Row(
              children: [
                // 左：公制
                Expanded(
                  child: CustomPaint(
                    painter: RulerPainter(
                      isCm: true,
                      pixelsPerCm: _config.pixelsPerCm,
                      offsetPx: _config.offsetPx,
                    ),
                    size: Size.infinite,
                  ),
                ),
                // 中间分隔线
                Container(width: 1, color: Colors.white12),
                // 右：英制
                Expanded(
                  child: CustomPaint(
                    painter: RulerPainter(
                      isCm: false,
                      pixelsPerCm: _config.pixelsPerCm,
                      offsetPx: _config.offsetPx,
                    ),
                    size: Size.infinite,
                  ),
                ),
              ],
            ),

            // ── 顶部信息栏 ────────────────────────
            Positioned(
              top: padding.top + 8,
              left: 12,
              right: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MeasurementLabel(
                    offsetPx: _config.offsetPx,
                    pixelsPerCm: _config.pixelsPerCm,
                  ),
                  GestureDetector(
                    onTap: _showCalibrationDialog,
                    child: const Icon(
                      Icons.tune,
                      color: Colors.white38,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),

            // ── 双击提示（首次显示后消失）─────────
            // 可选：添加首次使用引导文字
          ],
        ),
      ),
    );
  }
}
