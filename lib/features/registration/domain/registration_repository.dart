import 'registration_draft.dart';

/// Contrato del registro. Las pantallas solo conocen esta interfaz.
abstract interface class RegistrationRepository {
  /// Revisa el examen y devuelve las preguntas falladas (vacío si aprobó).
  Future<Set<int>> gradeExam(Map<int, int> answers);

  /// Envía todo a revisión y devuelve cómo va cada parte.
  Future<List<ReviewItem>> submit(RegistrationDraft draft);
}

class ReviewItem {
  const ReviewItem(this.title, this.status, {required this.approved});

  final String title;
  final String status;
  final bool approved;
}

/// Error con un mensaje listo para mostrar al usuario.
class RegistrationException implements Exception {
  const RegistrationException(this.message);

  final String message;

  @override
  String toString() => message;
}
