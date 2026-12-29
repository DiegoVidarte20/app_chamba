import '../../../core/domain/pricing.dart';
import 'job_request.dart';

/// Lo que muestra el Radar: el técnico, sus números y las solicitudes.
class RadarBoard {
  const RadarBoard({
    required this.firstName,
    required this.level,
    required this.today,
    required this.week,
    required this.payday,
    required this.requests,
  });

  final String firstName;
  final TechnicianLevel level;

  /// Ganado hoy y en la semana, en céntimos.
  final int today;
  final int week;

  /// Próxima liquidación.
  final DateTime payday;
  final List<JobRequest> requests;

  JobRequest? byId(String id) => requests.where((r) => r.id == id).firstOrNull;

  RadarBoard withRequests(List<JobRequest> requests) => RadarBoard(
    firstName: firstName,
    level: level,
    today: today,
    week: week,
    payday: payday,
    requests: requests,
  );
}

enum RadarFilter {
  all('Todas'),
  urgent('Lo antes posible'),
  scheduled('Programadas'),
  buildings('Edificios');

  const RadarFilter(this.label);

  final String label;

  bool accepts(JobRequest request) => switch (this) {
    all => true,
    urgent => request.urgent,
    scheduled => !request.urgent,
    buildings => request.company,
  };
}
