/// Form validators. Each returns an error message, or null when valid.
abstract final class Validators {
  /// Removes everything except numbers.
  static String digits(String? value) =>
      (value ?? '').replaceAll(RegExp(r'\D'), '');

  /// The value must not be empty; [message] is the error to show.
  static String? required(String? value, String message) =>
      (value ?? '').trim().isEmpty ? message : null;

  /// Must look like `name@site.com`.
  static String? email(String? value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((value ?? '').trim())
      ? null
      : 'Enter a valid email address';

  /// At least 8 characters.
  static String? password(String? value) => switch (value ?? '') {
    final text when text.length < 8 => 'Use at least 8 characters',
    final text when !text.contains(RegExp(r'\p{L}', unicode: true)) =>
      'Add at least one letter',
    final text when !text.contains(RegExp(r'\d')) => 'Add at least one number',
    _ => null,
  };

  /// 3 to 20 letters, numbers, dots or underscores.
  static String? username(String? value) =>
      RegExp(r'^[A-Za-z0-9_.]{3,20}$').hasMatch((value ?? '').trim())
      ? null
      : 'Use 3 to 20 letters, numbers, dots or underscores';

  /// Empty, or 7 to 15 digits with the usual phone symbols.
  static String? phone(String? value) {
    final text = (value ?? '').trim();
    final count = digits(text).length;
    final valid =
        RegExp(r'^\+?[\d\s().-]+$').hasMatch(text) && count >= 7 && count <= 15;
    return text.isEmpty || valid ? null : 'Enter a valid phone number';
  }

  /// Exactly 16 digits.
  static String? cardNumber(String? value) =>
      digits(value).length == 16 ? null : 'Enter the 16-digit card number';

  /// 16 digits, starting with 4.
  static String? visaNumber(String? value) {
    final error = cardNumber(value);
    if (error != null) return error;
    return digits(value).startsWith('4')
        ? null
        : 'Visa card numbers start with 4';
  }

  /// `MM/YY` that hasn't passed. Tests pass [now] to choose today's date.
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

  /// Exactly 3 digits.
  static String? cvv(String? value) =>
      digits(value).length == 3 ? null : 'Enter 3 digits';

  /// Accepts postal codes with letters, such as `K1A 0B1`, as well as ZIPs.
  static String? zip(String? value) {
    final code = (value ?? '').trim();
    // Letters and numbers, with single spaces or hyphens in between.
    final valid =
        RegExp(r'^[A-Za-z0-9]+([ -][A-Za-z0-9]+)*$').hasMatch(code) &&
        code.length >= 3 &&
        code.length <= 10 &&
        code.contains(RegExp(r'\d'));
    return valid ? null : 'Enter a valid ZIP or postal code';
  }

  /// Checks a street; the server needs at least 3 characters.
  static String? street(String? value) =>
      (value ?? '').trim().length < 3 ? 'Enter a street address' : null;

  /// Checks for a two-letter country code.
  static String? country(String? value) =>
      RegExp(r'^[A-Za-z]{2}$').hasMatch((value ?? '').trim())
      ? null
      : 'Use 2 letters';

  /// Checks a phone number that can't be left out.
  static String? deliveryPhone(String? value) =>
      required(value, 'Enter a phone number for the delivery') ?? phone(value);
}
