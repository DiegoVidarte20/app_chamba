import '../domain/registration_draft.dart';
import '../domain/registration_repository.dart';

/// SIMULADO: no sube nada y responde siempre lo mismo.
/// Reemplazar por la API real antes de publicar.
class FakeRegistrationRepository implements RegistrationRepository {
  const FakeRegistrationRepository();

  static const _delay = Duration(milliseconds: 600);
  static const _correct = {0: 0, 1: 0, 2: 0};

  @override
  Future<Set<int>> gradeExam(Map<int, int> answers) => Future.delayed(
    _delay,
    () => {
      for (final MapEntry(key: question, value: option) in _correct.entries)
        if (answers[question] != option) question,
    },
  );

  @override
  Future<List<ReviewItem>> submit(RegistrationDraft draft) => Future.delayed(
    _delay,
    () => const [
      ReviewItem('DNI y selfie', 'Aprobado', approved: true),
      ReviewItem('Examen', '3 de 3', approved: true),
      ReviewItem('Certificado Único Laboral', 'Revisando', approved: false),
      ReviewItem('RUC y SUNAT', 'Revisando', approved: false),
    ],
  );
}
