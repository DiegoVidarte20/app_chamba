import '../../../core/domain/job_slot.dart';
import '../../../core/domain/pricing.dart';
import '../../../core/domain/trade.dart';
import '../../../core/media/media_file.dart';
import '../../../core/media/sample_photo.dart';
import '../domain/job.dart';
import '../domain/jobs_repository.dart';

/// SIMULADO: los 2 trabajos del diseño y un cliente que aprueba todo.
/// Reemplazar por la API real antes de publicar.
class FakeJobsRepository implements JobsRepository {
  const FakeJobsRepository(this.now);

  final DateTime Function() now;

  static const _delay = Duration(milliseconds: 600);
  static const _clientThinks = Duration(milliseconds: 2500);

  @override
  Future<List<Job>> load() => Future.delayed(_delay, () {
    final today = now();
    DateTime inDays(int days) =>
        DateTime(today.year, today.month, today.day + days);

    return [
      Job(
        id: 'terma-ana',
        trade: Trade.electricidad,
        title: 'Mantenimiento de terma',
        client: 'Ana Mendoza',
        address: 'Av. Salaverry 2500',
        slot: JobSlot(inDays(0), TimeBlock.morning),
        labor: 5200,
        level: TechnicianLevel.pro,
        stage: JobStage.working,
        before: samplePhoto('antes.png'),
        extras: const [
          JobExtra(
            concept: 'Cambio de ánodo de magnesio',
            labor: 4000,
            status: ExtraStatus.approved,
          ),
        ],
      ),
      Job(
        id: 'bomba-edifica',
        trade: Trade.gasfiteria,
        title: 'Bomba de agua · cuarto de máquinas',
        client: 'Administradora Edifica',
        address: 'Calle Los Pinos 180, San Isidro',
        slot: JobSlot(inDays(2), TimeBlock.morning),
        labor: 26000,
        level: TechnicianLevel.pro,
      ),
    ];
  });

  @override
  Future<void> setOnTheWay(String id) => Future.delayed(_delay);

  @override
  Future<void> setArrived(String id) => Future.delayed(_delay);

  @override
  Future<void> start(
    String id, {
    required String code,
    required MediaFile before,
  }) => Future.delayed(_delay);

  @override
  Future<void> requestExtra(String id, JobExtra extra) =>
      Future.delayed(_delay);

  @override
  Future<ExtraStatus> extraDecision(String id) =>
      Future.delayed(_clientThinks, () => ExtraStatus.approved);

  @override
  Future<void> finish(String id, {required MediaFile after}) =>
      Future.delayed(_delay);

  @override
  Future<void> sendMessage(String id, String text) => Future.delayed(_delay);
}
