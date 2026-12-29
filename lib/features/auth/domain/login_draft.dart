/// Celular que se escribe en la pantalla 01 y se usa en la 02.
class LoginDraft {
  const LoginDraft({required this.phone, this.isNew = false});

  static const codeLength = 4;

  /// 9 dígitos, sin espacios ni +51.
  final String phone;

  /// Verdadero si va a registrarse: tras el código sigue el registro.
  final bool isNew;

  static bool isValidPhone(String value) => RegExp(r'^9\d{8}$').hasMatch(value);

  String get maskedPhone =>
      '+51 ${phone.substring(0, 3)} ··· ${phone.substring(6)}';
}
