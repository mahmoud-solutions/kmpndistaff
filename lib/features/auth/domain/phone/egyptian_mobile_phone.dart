/// Egyptian mobile numbers as the sign-in function accepts them
/// (010 / 011 / 012 / 015).
abstract final class EgyptianMobilePhone {
  static const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  static final RegExp _validInternational = RegExp(r'^201[0125]\d{8}$');

  /// What the person typed → `201xxxxxxxxx`, or null when it is not a valid
  /// Egyptian mobile. Accepts `1xxxxxxxxx`, `01xxxxxxxxx`, `201xxxxxxxxx`,
  /// `+201xxxxxxxxx`, spaces, dashes and Arabic digits.
  static String? normalizeToInternationalOrNull(String typed) {
    final digits = _westernDigitsOnly(typed);
    final international = switch (digits.length) {
      10 when digits.startsWith('1') => '20$digits',
      11 when digits.startsWith('01') => '2$digits',
      12 when digits.startsWith('201') => digits,
      _ => null,
    };
    if (international == null) return null;
    return _validInternational.hasMatch(international) ? international : null;
  }

  static String _westernDigitsOnly(String text) {
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      final char = String.fromCharCode(rune);
      final arabicIndex = _arabicDigits.indexOf(char);
      if (arabicIndex >= 0) {
        buffer.write(arabicIndex);
      } else if (rune >= 0x30 && rune <= 0x39) {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }
}
