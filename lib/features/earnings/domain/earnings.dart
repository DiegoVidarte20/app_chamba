/// Boleta que CHAMBA emite a nombre del técnico.
class Receipt {
  const Receipt({
    required this.client,
    required this.concept,
    required this.date,
    required this.amount,
    this.number,
  });

  final String client;
  final String concept;
  final DateTime date;

  /// En céntimos.
  final int amount;

  /// Null mientras espera a que el cliente pague.
  final String? number;

  bool get issued => number != null;
}

/// Movimiento del estado de cuenta. Negativo si es un descuento.
class Movement {
  const Movement(this.title, this.detail, this.amount);

  final String title;
  final String detail;
  final int amount;
}

/// Números de Mis ingresos, en céntimos.
class Earnings {
  const Earnings({
    required this.payday,
    required this.payout,
    required this.payoutJobs,
    required this.today,
    required this.week,
    required this.month,
    required this.year,
    required this.rusCategory,
    required this.rusQuota,
    required this.rusLimit,
    required this.receipts,
    required this.movements,
  });

  /// Próxima liquidación.
  final DateTime payday;
  final int payout;
  final int payoutJobs;
  final int today;
  final int week;

  /// También es lo vendido en el mes para el Nuevo RUS.
  final int month;
  final int year;
  final int rusCategory;
  final int rusQuota;
  final int rusLimit;
  final List<Receipt> receipts;
  final List<Movement> movements;

  double get rusProgress => (month / rusLimit).clamp(0, 1);

  /// Cuánto más puede vender este mes sin pasarse de categoría.
  int get rusLeft => rusLimit - month;

  bool get overLimit => month > rusLimit;

  /// Suma un trabajo recién terminado.
  Earnings plus(int amount, Receipt receipt) => Earnings(
    payday: payday,
    payout: payout + amount,
    payoutJobs: payoutJobs + 1,
    today: today + amount,
    week: week + amount,
    month: month + amount,
    year: year + amount,
    rusCategory: rusCategory,
    rusQuota: rusQuota,
    rusLimit: rusLimit,
    receipts: [receipt, ...receipts],
    movements: movements,
  );
}

/// Contrato de Mis ingresos. Las pantallas solo conocen esta interfaz.
abstract interface class EarningsRepository {
  Future<Earnings> load();
}
