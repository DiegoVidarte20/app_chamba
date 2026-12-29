import '../../../core/domain/job_slot.dart';
import '../../../core/domain/pricing.dart';
import '../../../core/domain/trade.dart';
import '../../../core/utils/format.dart';
import '../../jobs/domain/job.dart';
import '../domain/job_request.dart';
import '../domain/radar_board.dart';
import '../domain/radar_repository.dart';

/// SIMULADO: las 4 solicitudes del diseño, con fechas a partir de hoy.
/// Reemplazar por la API real antes de publicar.
class FakeRadarRepository implements RadarRepository {
  const FakeRadarRepository(this.now);

  final DateTime Function() now;

  static const _delay = Duration(milliseconds: 600);

  @override
  Future<RadarBoard> load() => Future.delayed(_delay, _board);

  @override
  Future<void> setOnline(bool online) => Future.delayed(_delay);

  @override
  Future<void> ask(String requestId, String question) => Future.delayed(_delay);

  @override
  Future<void> sendOffer(String requestId, JobOffer offer) =>
      Future.delayed(_delay);

  @override
  Future<Job> accept(String requestId) => Future.delayed(_delay, () {
    final request = _board().byId(requestId)!;
    return Job(
      id: request.id,
      trade: request.trade,
      title: request.title,
      client: 'Rosa Quintana',
      address: 'Jr. Huiracocha 1420, Jesús María',
      slot: request.slot,
      labor: request.fixed!.labor,
      level: TechnicianLevel.pro,
    );
  });

  RadarBoard _board() {
    final today = now();
    DateTime inDays(int days) =>
        DateTime(today.year, today.month, today.day + days);

    return RadarBoard(
      firstName: 'Jorge',
      level: TechnicianLevel.pro,
      today: 0,
      week: 119000,
      payday: nextPayday(today),
      requests: [
        const JobRequest(
          id: 'fuga',
          trade: Trade.gasfiteria,
          title: 'Fuga de agua · Baño',
          detail: 'Gotea por la llave de paso, el piso se moja cada noche.',
          district: 'Miraflores',
          distanceKm: 1.1,
          offers: 3,
          verified: true,
          photos: ['foto_baño.jpg'],
          questions: ['¿Fuga constante?', '¿PVC o cobre?', '¿Llave de paso?'],
        ),
        JobRequest(
          id: 'terma-fija',
          trade: Trade.electricidad,
          title: 'Mantenimiento de terma',
          district: 'Jesús María',
          distanceKm: 0.8,
          slot: JobSlot(inDays(2), TimeBlock.morning),
          verified: true,
          fixed: const FixedPrice(
            labor: 5200,
            price: 6000,
            campaign: 'campaña de Juan',
            includes: [
              'Limpieza de la terma',
              'Revisión de la resistencia',
              'Revisión del ánodo',
            ],
          ),
        ),
        JobRequest(
          id: 'bomba',
          trade: Trade.gasfiteria,
          title: 'Bomba de agua · cuarto de máquinas',
          detail: 'La bomba vibra y pierde presión en pisos altos.',
          district: 'San Isidro',
          distanceKm: 2.4,
          slot: JobSlot(inDays(1), TimeBlock.morning),
          company: true,
          wantsInvoice: true,
          guaranteed: true,
          questions: const [
            '¿Marca y potencia?',
            '¿Hay bomba de respaldo?',
            '¿Horario de acceso?',
          ],
          quickAmounts: const [200, 230, 260, 300, 350],
        ),
        JobRequest(
          id: 'terma-nueva',
          trade: Trade.electricidad,
          title: 'Instalar terma eléctrica · Baño',
          detail: 'Terma nueva de 80 L, ya la tengo en casa.',
          district: 'Lince',
          distanceKm: 3,
          slot: JobSlot(inDays(4), TimeBlock.afternoon),
          verified: true,
          questions: const [
            '¿Hay punto eléctrico?',
            '¿Pared de ladrillo?',
            '¿Hay llave térmica?',
          ],
          quickAmounts: const [100, 120, 150, 180, 220],
        ),
      ],
    );
  }
}
