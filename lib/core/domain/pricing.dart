/// Nivel del técnico: mientras más alto, menos tarifa cobra CHAMBA.
enum TechnicianLevel {
  base('BASE', 0.20),
  pro('PRO', 0.15),
  elite('ÉLITE', 0.10);

  const TechnicianLevel(this.label, this.feeRate);

  final String label;

  /// Sobre la mano de obra y sin IGV.
  final double feeRate;
}

const _igv = 0.18;

/// Lo que paga el cliente para que el técnico reciba [labor], en céntimos.
/// Misma fórmula que la App Cliente. El monto final lo calcula la API.
int clientPriceFor(int labor, TechnicianLevel level) =>
    (labor * (1 + level.feeRate * (1 + _igv))).round();
