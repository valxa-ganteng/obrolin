final _nonDigit = RegExp(r'\D');
final _leadingZeros = RegExp(r'^0+');

/// ('+62', '0812-3456-789') -> '+628123456789'.
/// Input yang diawali '+' dianggap sudah lengkap.
String toE164(String dialCode, String input) {
  final digits = input.replaceAll(_nonDigit, '');
  if (input.trimLeft().startsWith('+')) {
    return '+$digits';
  }
  final code = dialCode.replaceAll(_nonDigit, '');
  return '+$code${digits.replaceFirst(_leadingZeros, '')}';
}
