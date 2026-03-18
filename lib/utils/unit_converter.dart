/// 单位转换工具。
class UnitConverter {
  UnitConverter._();

  static const double cmPerInch = 2.54;
  static const double inchesPerCm = 1.0 / 2.54;

  /// 厘米 → 英寸。
  static double cmToInches(double cm) => cm * inchesPerCm;

  /// 英寸 → 厘米。
  static double inchesToCm(double inches) => inches * cmPerInch;

  /// 将小数英寸格式化为分数形式（精度到 1/16 英寸）。
  ///
  /// 例如：1.75 → "1 3/4"，0.5 → "1/2"，2.0 → "2"
  static String formatInchFraction(double totalInches) {
    if (totalInches < 0) return '-${formatInchFraction(-totalInches)}';

    final int whole = totalInches.floor();
    final double frac = totalInches - whole;

    // 四舍五入到最近的 1/16
    int sixteenths = (frac * 16).round();
    if (sixteenths == 16) {
      // 进位
      return formatInchFraction((whole + 1).toDouble());
    }
    if (sixteenths == 0) return '$whole';

    // 约分
    final int g = _gcd(sixteenths, 16);
    final int num = sixteenths ~/ g;
    final int den = 16 ~/ g;
    return whole > 0 ? '$whole $num/$den' : '$num/$den';
  }

  static int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);
}
