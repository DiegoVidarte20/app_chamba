import '../../../core/utils/format.dart';
import '../domain/earnings.dart';

/// SIMULADO: los números del diseño, con fechas a partir de hoy.
/// Reemplazar por la API real antes de publicar.
class FakeEarningsRepository implements EarningsRepository {
  const FakeEarningsRepository(this.now);

  final DateTime Function() now;

  static const _delay = Duration(milliseconds: 600);

  @override
  Future<Earnings> load() => Future.delayed(_delay, () {
    final today = now();
    final payday = nextPayday(today);
    DateTime before(DateTime t, int days) =>
        DateTime(t.year, t.month, t.day - days);
    DateTime month(int back) => DateTime(today.year, today.month - back, 14);

    final lastPayday = before(payday, 7);

    return Earnings(
      payday: payday,
      payout: 204000,
      payoutJobs: 7,
      today: 0,
      week: 119000,
      month: 276000,
      year: 2130000,
      rusCategory: 1,
      rusQuota: 2000,
      rusLimit: 500000,
      receipts: [
        Receipt(
          client: 'Ana Mendoza',
          concept: 'Cambio de grifería',
          date: before(today, 1),
          amount: 12000,
        ),
        Receipt(
          client: 'PSI S.A.C.',
          concept: '5 trabajos de la semana',
          date: before(today, 4),
          amount: 87000,
          number: 'B001-00213',
        ),
      ],
      movements: [
        Movement('Depósito a tu BCP', formatDay(lastPayday), 98000),
        for (final back in [1, 2])
          Movement(
            'Pago a SUNAT',
            '${formatDay(month(back))} · cuota de '
                '${formatMonth(month(back + 1))}',
            -2000,
          ),
      ],
    );
  });
}
