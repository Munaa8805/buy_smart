/// Form validators. Each returns an error message, or null when valid.
abstract final class Validators {
  static String digits(String? value) =>
      (value ?? '').replaceAll(RegExp(r'\D'), '');

  static String? required(String? value, String message) =>
      (value ?? '').trim().isEmpty ? message : null;

  static String? email(String? value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((value ?? '').trim())
      ? null
      : 'Enter a valid email address';

  static String? password(String? value) =>
      (value ?? '').length >= 8 ? null : 'Use at least 8 characters';

  static String? username(String? value) =>
      RegExp(r'^[A-Za-z0-9_.]{3,20}$').hasMatch((value ?? '').trim())
      ? null
      : 'Use 3 to 20 letters, numbers, dots or underscores';

  static String? cardNumber(String? value) =>
      digits(value).length == 16 ? null : 'Enter the 16-digit card number';

  static String? visaNumber(String? value) {
    final error = cardNumber(value);
    if (error != null) return error;
    return digits(value).startsWith('4')
        ? null
        : 'Visa card numbers start with 4';
  }

  static String? expiry(String? value, {DateTime? now}) {
    final raw = digits(value);
    if (raw.length != 4) return 'Use MM/YY';
    final month = int.parse(raw.substring(0, 2));
    final year = 2000 + int.parse(raw.substring(2));
    if (month < 1 || month > 12) return 'Use a month from 01 to 12';
    // Cards are valid through the last day of the expiry month.
    final today = now ?? DateTime.now();
    return DateTime(year, month + 1).isAfter(today) ? null : 'Card has expired';
  }

  static String? cvv(String? value) =>
      digits(value).length == 3 ? null : 'Enter 3 digits';

  /// Accepts postal codes with letters, such as `K1A 0B1`, as well as ZIPs.
  static String? zip(String? value) {
    final code = (value ?? '').trim();
    final valid =
        RegExp(r'^[A-Za-z0-9]+([ -][A-Za-z0-9]+)*$').hasMatch(code) &&
        code.length >= 3 &&
        code.length <= 10 &&
        code.contains(RegExp(r'\d'));
    return valid ? null : 'Enter a valid ZIP or postal code';
  }
}
