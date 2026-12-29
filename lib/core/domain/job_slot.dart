import '../utils/format.dart';

/// Bloques del día, los mismos de la App Cliente.
enum TimeBlock {
  morning('mañana', '8–12'),
  afternoon('tarde', '2–6');

  const TimeBlock(this.label, this.hours);

  final String label;
  final String hours;
}

/// Día y bloque de una visita programada.
class JobSlot {
  const JobSlot(this.day, this.block);

  final DateTime day;
  final TimeBlock block;

  /// "dom 18, mañana"
  String get short => '${formatWeekday(day)}, ${block.label}';

  /// "Domingo 18 · mañana (8–12)"
  String get long =>
      '${formatLongWeekday(day)} · ${block.label} (${block.hours})';
}
