const _weekdays = [
  'lunes', 'martes', 'miércoles', 'jueves', //
  'viernes', 'sábado', 'domingo',
];

const _months = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', //
  'julio', 'agosto', 'setiembre', 'octubre', 'noviembre', 'diciembre',
];

/// Próximo viernes (hoy, si es viernes): el día de las liquidaciones.
DateTime nextPayday(DateTime now) =>
    DateTime(now.year, now.month, now.day + (DateTime.friday - now.weekday) % 7);

/// 12947 → "S/ 129.47". El dinero se guarda en céntimos para no perder
/// exactitud.
String formatMoney(int cents) =>
    '${_grouped(cents ~/ 100)}.${(cents % 100).toString().padLeft(2, '0')}';

/// 119000 → "S/ 1 190". Redondea a soles, para totales.
String formatSoles(int cents) => _grouped((cents / 100).round());

String _grouped(int soles) {
  final digits = '$soles'.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]} ',
  );
  return 'S/ $digits';
}

/// "10:05"
String formatTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}';

/// "vie 13"
String formatWeekday(DateTime t) =>
    '${_weekdays[t.weekday - 1].substring(0, 3)} ${t.day}';

/// "Domingo 18"
String formatLongWeekday(DateTime t) {
  final name = _weekdays[t.weekday - 1];
  return '${name[0].toUpperCase()}${name.substring(1)} ${t.day}';
}

/// "31 oct"
String formatDay(DateTime t) =>
    '${t.day} ${_months[t.month - 1].substring(0, 3)}';

/// "noviembre"
String formatMonth(DateTime t) => _months[t.month - 1];

/// "hace 10 min"
String formatAgo(DateTime t, DateTime now) {
  final elapsed = now.difference(t);
  if (elapsed.inMinutes < 1) return 'hace un momento';
  if (elapsed.inHours < 1) return 'hace ${elapsed.inMinutes} min';
  if (elapsed.inDays < 1) return 'hace ${elapsed.inHours} h';
  return 'hace ${elapsed.inDays} d';
}
