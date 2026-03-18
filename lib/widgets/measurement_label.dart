import 'package:flutter/material.dart';
import '../utils/unit_converter.dart';

/// 屏幕顶部的测量偏移量显示标签。
///
/// 显示当前屏幕顶端对应的尺子刻度值（公制 + 英制），
/// 让用户直观了解当前对齐位置。
class MeasurementLabel extends StatelessWidget {
  /// 0 刻度线距屏幕顶部的像素偏移。
  final double offsetPx;

  /// 每厘米对应的逻辑像素数。
  final double pixelsPerCm;

  const MeasurementLabel({
    super.key,
    required this.offsetPx,
    required this.pixelsPerCm,
  });

  @override
  Widget build(BuildContext context) {
    // 屏幕顶端对应的刻度值：负 offsetPx / pixelsPerCm
    final double topCm = -offsetPx / pixelsPerCm;
    final double topIn = UnitConverter.cmToInches(topCm);

    // 格式化
    final String cmText = topCm >= 0
        ? topCm.toStringAsFixed(1)
        : '-${(-topCm).toStringAsFixed(1)}';
    final String inText = topIn >= 0
        ? topIn.toStringAsFixed(2)
        : '-${(-topIn).toStringAsFixed(2)}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$cmText cm  |  $inText in',
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 12,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
