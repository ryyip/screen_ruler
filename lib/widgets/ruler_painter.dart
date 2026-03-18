import 'dart:math' as math;
import 'package:flutter/material.dart';

/// 尺子刻度自定义绘制器。
///
/// - [isCm] 为 `true` 时绘制公制（厘米/毫米）刻度，从左边缘向右出刻度线。
/// - [isCm] 为 `false` 时绘制英制（英寸/分数英寸）刻度，从右边缘向左出刻度线。
/// - [pixelsPerCm] 为每厘米对应的逻辑像素数（由校准值决定）。
/// - [offsetPx] 为 0 刻度线距屏幕顶部的像素偏移（可负值）。
class RulerPainter extends CustomPainter {
  final bool isCm;
  final double pixelsPerCm;
  final double offsetPx;

  // ── 公制刻度线长度（逻辑像素）──────────────────
  static const double _tickMm = 10.0; // 每 1 mm
  static const double _tick5Mm = 18.0; // 每 5 mm（半厘米）
  static const double _tickCm = 28.0; // 每 1 cm（主刻度）

  // ── 英制刻度线长度（逻辑像素）──────────────────
  static const double _tick16th = 8.0; // 每 1/16 in
  static const double _tick8th = 12.0; // 每 1/8 in
  static const double _tick4th = 16.0; // 每 1/4 in
  static const double _tickHalf = 22.0; // 每 1/2 in
  static const double _tickInch = 32.0; // 每 1 in（主刻度）

  // 标签距刻度末端的间距
  static const double _labelMargin = 4.0;

  const RulerPainter({
    required this.isCm,
    required this.pixelsPerCm,
    required this.offsetPx,
  });

  double get _pixelsPerInch => pixelsPerCm * 2.54;

  @override
  void paint(Canvas canvas, Size size) {
    // 背景
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF1A1A1A),
    );

    if (isCm) {
      _drawMetric(canvas, size);
    } else {
      _drawImperial(canvas, size);
    }

    // 单位标签（右上角 / 左上角，视边）
    _drawUnitLabel(canvas, size);
  }

  // ────────────────────────────────────────────
  // 公制刻度绘制（左边缘 → 右）
  // ────────────────────────────────────────────
  void _drawMetric(Canvas canvas, Size size) {
    final double pixelsPerMm = pixelsPerCm / 10.0;
    if (pixelsPerMm <= 0) return;

    // 计算屏幕内可见的 mm 刻度范围
    final int firstMm = math.max(0, ((-offsetPx) / pixelsPerMm).floor());
    final int lastMm = ((size.height - offsetPx) / pixelsPerMm).ceil();

    final paintMajor = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5;
    final paintMinor = Paint()
      ..color = Colors.white60
      ..strokeWidth = 1.0;

    for (int i = firstMm; i <= lastMm; i++) {
      final double y = offsetPx + i * pixelsPerMm;
      if (y < 0 || y > size.height) continue;

      double tickLen;
      bool isMajor = i % 10 == 0; // 厘米主刻度
      bool isMid = i % 5 == 0; // 半厘米

      if (isMajor) {
        tickLen = _tickCm;
      } else if (isMid) {
        tickLen = _tick5Mm;
      } else {
        tickLen = _tickMm;
      }

      canvas.drawLine(
        Offset(0, y),
        Offset(tickLen, y),
        isMajor ? paintMajor : paintMinor,
      );

      // 主刻度绘制数字标签
      if (isMajor) {
        final int cmValue = i ~/ 10;
        _drawLabel(
          canvas,
          label: '$cmValue',
          x: tickLen + _labelMargin,
          y: y,
          fromLeft: true,
          fontSize: cmValue == 0 ? 11.0 : 13.0,
        );
      }
    }
  }

  // ────────────────────────────────────────────
  // 英制刻度绘制（右边缘 → 左）
  // ────────────────────────────────────────────
  void _drawImperial(Canvas canvas, Size size) {
    final double pixelsPerSixteenth = _pixelsPerInch / 16.0;
    if (pixelsPerSixteenth <= 0) return;

    final int firstTick = math.max(0, ((-offsetPx) / pixelsPerSixteenth).floor());
    final int lastTick = ((size.height - offsetPx) / pixelsPerSixteenth).ceil();

    final paintMajor = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5;
    final paintMinor = Paint()
      ..color = Colors.white60
      ..strokeWidth = 1.0;

    for (int i = firstTick; i <= lastTick; i++) {
      final double y = offsetPx + i * pixelsPerSixteenth;
      if (y < 0 || y > size.height) continue;

      double tickLen;
      bool isMajor = i % 16 == 0; // 英寸主刻度

      if (isMajor) {
        tickLen = _tickInch;
      } else if (i % 8 == 0) {
        tickLen = _tickHalf; // 1/2 inch
      } else if (i % 4 == 0) {
        tickLen = _tick4th; // 1/4 inch
      } else if (i % 2 == 0) {
        tickLen = _tick8th; // 1/8 inch
      } else {
        tickLen = _tick16th; // 1/16 inch
      }

      canvas.drawLine(
        Offset(size.width, y),
        Offset(size.width - tickLen, y),
        isMajor ? paintMajor : paintMinor,
      );

      // 主刻度绘制数字标签
      if (isMajor) {
        final int inchValue = i ~/ 16;
        _drawLabel(
          canvas,
          label: '$inchValue',
          x: size.width - tickLen - _labelMargin,
          y: y,
          fromLeft: false,
          fontSize: inchValue == 0 ? 11.0 : 13.0,
        );
      }
    }
  }

  // ────────────────────────────────────────────
  // 绘制文字标签
  // ────────────────────────────────────────────
  void _drawLabel(
    Canvas canvas, {
    required String label,
    required double x,
    required double y,
    required bool fromLeft, // true = 左对齐，false = 右对齐
    double fontSize = 13.0,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w400,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final double dx = fromLeft ? x : x - tp.width;
    final double dy = y - tp.height / 2;
    tp.paint(canvas, Offset(dx, dy));
  }

  // ────────────────────────────────────────────
  // 单位名称标签
  // ────────────────────────────────────────────
  void _drawUnitLabel(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: TextSpan(
        text: isCm ? 'cm' : 'in',
        style: const TextStyle(
          color: Colors.white38,
          fontSize: 15,
          fontWeight: FontWeight.w300,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    // 公制：左上角；英制：右上角
    final double dx = isCm ? 4.0 : size.width - tp.width - 4.0;
    tp.paint(canvas, Offset(dx, 6.0));
  }

  @override
  bool shouldRepaint(covariant RulerPainter old) {
    return old.pixelsPerCm != pixelsPerCm ||
        old.offsetPx != offsetPx ||
        old.isCm != isCm;
  }
}
