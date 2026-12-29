import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Barra de avance naranja. [value] va de 0 a 1.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar(this.value, {super.key, this.color = AppColors.accent});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: value,
      minHeight: 6,
      color: color,
      backgroundColor: AppColors.border,
      borderRadius: BorderRadius.circular(3),
    );
  }
}
