import '../../../core/media/media_file.dart';
import 'job.dart';

/// Contrato de Mis trabajos. Las pantallas solo conocen esta interfaz.
/// Todo puede lanzar [JobException].
abstract interface class JobsRepository {
  Future<List<Job>> load();

  /// Avisa al cliente que el técnico salió.
  Future<void> setOnTheWay(String id);

  Future<void> setArrived(String id);

  /// Empieza el trabajo con el código que da el cliente en la puerta.
  Future<void> start(
    String id, {
    required String code,
    required MediaFile before,
  });

  Future<void> requestExtra(String id, JobExtra extra);

  /// Espera a que el cliente responda la ampliación.
  Future<ExtraStatus> extraDecision(String id);

  Future<void> finish(String id, {required MediaFile after});

  Future<void> sendMessage(String id, String text);
}

/// Error con un mensaje listo para mostrar al usuario.
class JobException implements Exception {
  const JobException(this.message);

  final String message;

  @override
  String toString() => message;
}
