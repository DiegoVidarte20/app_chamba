/// Antes de que el cliente elija no se comparten teléfonos. Es la misma regla
/// de la App Cliente; la API debe volver a revisarlo.
bool sharesContact(String text) => _phone.hasMatch(text) || _app.hasMatch(text);

const contactWarning =
    'Sin teléfonos ni WhatsApp: los datos se comparten cuando el cliente te '
    'elige.';

/// 7 dígitos o más, aunque vengan separados.
final _phone = RegExp(r'\d(?:[\s.-]?\d){6,}');
final _app = RegExp(r'was+ap|wh?ats+ap+|\bwsp\b|\bwpp\b', caseSensitive: false);
