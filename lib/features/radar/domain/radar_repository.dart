import '../../jobs/domain/job.dart';
import 'job_request.dart';
import 'radar_board.dart';

/// Contrato del Radar. Las pantallas solo conocen esta interfaz.
/// Todo puede lanzar [RadarException].
abstract interface class RadarRepository {
  Future<RadarBoard> load();

  Future<void> setOnline(bool online);

  Future<void> ask(String requestId, String question);

  /// Envía la oferta, o reemplaza la que ya había.
  Future<void> sendOffer(String requestId, JobOffer offer);

  /// Toma un trabajo a precio fijo. Falla si otro técnico llegó primero.
  /// Devuelve el trabajo con el cliente y la dirección exacta.
  Future<Job> accept(String requestId);
}

/// Error con un mensaje listo para mostrar al usuario.
class RadarException implements Exception {
  const RadarException(this.message);

  final String message;

  @override
  String toString() => message;
}
