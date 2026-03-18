import '../models/ruler_config.dart';

/// 屏幕尺寸计算工具。
///
/// Flutter 的逻辑像素并不直接暴露物理 DPI，因此精确测量需要用户手动校准。
/// 本工具类提供基于 [devicePixelRatio] 的粗略估算，以及校准数据的读取接口。
class DimensionsUtils {
  DimensionsUtils._();

  /// 根据设备像素比估算每厘米逻辑像素数。
  ///
  /// Flutter 基准密度为 160 ldpi，1 cm ≈ 0.3937 in，
  /// 故基准下 1 cm ≈ 63 逻辑像素。但实际手机 DPI 差异较大，
  /// 此处仅返回回退值，建议通过校准确认。
  static double estimatePixelsPerCm(double devicePixelRatio) {
    // 不同手机物理 DPI 差异显著，无法仅凭 devicePixelRatio 精确推算。
    // 返回回退值，触发用户校准流程。
    return RulerConfig.fallbackPixelsPerCm;
  }

  /// 将逻辑像素距离转换为厘米。
  static double pixelsToCm(double pixels, double pixelsPerCm) {
    return pixels / pixelsPerCm;
  }

  /// 将逻辑像素距离转换为英寸。
  static double pixelsToInches(double pixels, double pixelsPerCm) {
    return pixels / (pixelsPerCm * 2.54);
  }

  /// 将厘米转换为逻辑像素。
  static double cmToPixels(double cm, double pixelsPerCm) {
    return cm * pixelsPerCm;
  }
}
