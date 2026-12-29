import 'package:flutter/material.dart';

import '../domain/trade.dart';
import 'app_icon.dart';
import 'app_icon_box.dart';

/// Cuadrito con el ícono del oficio.
class TradeIconBox extends StatelessWidget {
  const TradeIconBox(this.trade, {super.key, this.size = 44});

  final Trade trade;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AppIconBox(
      switch (trade) {
        Trade.pintura => AppIcons.pintura,
        Trade.gasfiteria => AppIcons.gasfiteria,
        Trade.electricidad => AppIcons.electricidad,
        Trade.cerrajeria => AppIcons.cerrajeria,
        Trade.limpieza => AppIcons.limpieza,
        Trade.aire => AppIcons.aire,
      },
      size: size,
      iconSize: size / 2,
    );
  }
}
