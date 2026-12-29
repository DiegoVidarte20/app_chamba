/// Oficios de CHAMBA. Son las mismas categorías de la App Cliente.
enum Trade {
  pintura('Pintura'),
  gasfiteria('Gasfitería'),
  electricidad('Electricidad'),
  cerrajeria('Cerrajería'),
  limpieza('Limpieza'),
  aire('Aire acond.');

  const Trade(this.label);

  final String label;
}

const maxTrades = 3;

/// Marca o quita un oficio; el primero es el principal. Devuelve null si ya
/// hay [maxTrades].
List<Trade>? toggleTrade(List<Trade> trades, Trade trade) {
  if (trades.contains(trade)) return [...trades]..remove(trade);
  return trades.length == maxTrades ? null : [...trades, trade];
}
