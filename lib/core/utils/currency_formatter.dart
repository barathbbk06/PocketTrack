import '../constants/app_constants.dart';

/// Formats integer paise values as Indian Rupee (₹) strings.
String formatInr(int paise, {bool showPositiveSign = false}) {
  final isNegative = paise < 0;
  final absPaise = paise.abs();
  final rupees = absPaise ~/ 100;
  final remainingPaise = absPaise % 100;

  final formattedRupees = _formatIndianGrouping(rupees);
  final paiseSuffix = remainingPaise == 0
      ? ''
      : '.${remainingPaise.toString().padLeft(2, '0')}';

  final prefix = isNegative
      ? '-'
      : showPositiveSign && paise > 0
      ? '+'
      : '';

  return '$prefix${AppConstants.currencySymbol}$formattedRupees$paiseSuffix';
}

String _formatIndianGrouping(int value) {
  final digits = value.toString();
  if (digits.length <= 3) {
    return digits;
  }

  final lastThree = digits.substring(digits.length - 3);
  final leading = digits.substring(0, digits.length - 3);
  final buffer = StringBuffer();

  for (var i = 0; i < leading.length; i++) {
    final remaining = leading.length - i;
    buffer.write(leading[i]);
    if (remaining > 1 && remaining.isOdd) {
      buffer.write(',');
    }
  }

  return '$buffer,$lastThree';
}
