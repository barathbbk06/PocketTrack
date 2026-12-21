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

/// Parses a user-entered INR string (up to 2 decimals) into integer paise.
/// Returns `null` if the input is invalid or (unless [allowZero] is true) not > 0.
int? parseInrToPaise(String raw, {bool allowZero = false}) {
  final cleaned = raw.trim().replaceAll(',', '').replaceAll('₹', '');
  if (cleaned.isEmpty) {
    return null;
  }
  final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(cleaned);
  if (match == null) {
    return null;
  }
  final rupees = int.tryParse(match.group(1)!);
  if (rupees == null) {
    return null;
  }
  final paisePart = (match.group(2) ?? '').padRight(2, '0');
  final paise = int.tryParse(paisePart) ?? 0;
  final total = rupees * 100 + paise;
  if (allowZero) {
    return total >= 0 ? total : null;
  }
  return total > 0 ? total : null;
}
