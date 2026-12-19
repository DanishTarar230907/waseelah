/// Pure form validators. Return null when valid, otherwise a message key understood by the UI layer.
abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phone = RegExp(r'^\+?[0-9\s-]{10,15}$');

  static bool isEmail(String? v) => v != null && _email.hasMatch(v.trim());
  static bool isPhone(String? v) => v != null && _phone.hasMatch(v.trim());
  static bool isStrongEnough(String? v) => v != null && v.length >= 8;

  /// Normalises Pakistani numbers to E.164 (03xx -> +923xx) for phone sign-in.
  static String toE164(String input) {
    final digits = input.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.startsWith('+')) return digits;
    if (digits.startsWith('00')) return '+${digits.substring(2)}';
    if (digits.startsWith('0')) return '+92${digits.substring(1)}';
    return '+$digits';
  }
}
