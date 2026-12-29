import '../../../core/domain/pricing.dart';
import '../../../core/domain/trade.dart';
import '../../../core/media/media_file.dart';
import '../../../core/utils/format.dart';
import '../domain/profile_repository.dart';
import '../domain/technician_profile.dart';

/// SIMULADO: el técnico del diseño. No guarda ni sube nada.
/// Reemplazar por la API real antes de publicar.
class FakeProfileRepository implements ProfileRepository {
  const FakeProfileRepository(this.now);

  final DateTime Function() now;

  static const _delay = Duration(milliseconds: 600);

  @override
  Future<TechnicianProfile> load() => Future.delayed(_delay, () {
    final today = now();
    final payday = formatWeekday(nextPayday(today));

    return TechnicianProfile(
      name: 'Jorge Luna',
      phone: '912345678',
      level: TechnicianLevel.pro,
      rating: '4.9',
      jobs: 212,
      trades: const [Trade.gasfiteria, Trade.electricidad],
      zones: const ['Miraflores', 'San Isidro', 'Jesús María'],
      about: '15 años en gasfitería y electricidad. Puntual y ordenado.',
      eliteProgress: 0.5,
      verifiedWorks: 6,
      works: const [
        PortfolioWork('Cambio de llave de paso'),
        PortfolioWork('Fuga en montante'),
        PortfolioWork('Instalación de terma'),
        PortfolioWork('Tablero de áreas comunes'),
      ],
      notices: [
        ProfileNotice(
          title: 'Ampliación aprobada',
          text: 'Ana aprobó: Cambio de ánodo de magnesio.',
          time: today.subtract(const Duration(minutes: 10)),
          target: NoticeTarget.jobs,
        ),
        ProfileNotice(
          title: 'Liquidación',
          text: 'Tu liquidación del $payday suma S/ 2 040.00 (7 trabajos).',
          time: today.subtract(const Duration(hours: 2)),
          target: NoticeTarget.earnings,
        ),
      ],
      account: const PayoutAccount(Bank.bcp, AccountType.savings, '4821'),
      ruc: '10471209331',
      rusCategory: 1,
      approvedOn: DateTime(today.year, today.month - 2, 3),
      culName: 'CUL_jorge_luna.pdf',
    );
  });

  @override
  Future<void> save(TechnicianProfile profile) => Future.delayed(_delay);

  @override
  Future<void> sendIdentity({
    required MediaFile front,
    required MediaFile back,
    required MediaFile selfie,
  }) => Future.delayed(_delay);

  @override
  Future<void> sendCul(MediaFile pdf) => Future.delayed(_delay);

  @override
  Future<void> changeAccount(PayoutAccountForm form) => Future.delayed(_delay);

  @override
  Future<void> setAccess({required bool revoked}) => Future.delayed(_delay);
}
