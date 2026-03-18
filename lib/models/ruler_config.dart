/// 尺子配置模型，保存校准参数和当前偏移量。
class RulerConfig {
  /// 校准回退值：逻辑像素 / 厘米。
  /// 许多 Android 手机物理 DPI ≈ 300–320，配合 devicePixelRatio ≈ 3 后
  /// 逻辑像素约 38–42 px/cm，此处取保守值供校准前使用。
  static const double fallbackPixelsPerCm = 37.8;

  /// 每逻辑像素对应的厘米数（由校准决定）。
  final double pixelsPerCm;

  /// 尺子纵向滚动偏移（逻辑像素）。
  /// 正值 → 0 刻度线向下移动；负值 → 0 刻度线移出屏幕上方。
  final double offsetPx;

  const RulerConfig({
    this.pixelsPerCm = fallbackPixelsPerCm,
    this.offsetPx = 0.0,
  });

  /// 每毫米对应的逻辑像素数。
  double get pixelsPerMm => pixelsPerCm / 10.0;

  /// 每英寸对应的逻辑像素数（1 inch = 2.54 cm）。
  double get pixelsPerInch => pixelsPerCm * 2.54;

  RulerConfig copyWith({double? pixelsPerCm, double? offsetPx}) {
    return RulerConfig(
      pixelsPerCm: pixelsPerCm ?? this.pixelsPerCm,
      offsetPx: offsetPx ?? this.offsetPx,
    );
  }
}
