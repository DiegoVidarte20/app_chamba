import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_icon.dart';

/// Ícono dentro de un cuadrito, gris si no se dice otro color.
class AppIconBox extends StatelessWidget {
  const AppIconBox(
    this.icon, {
    super.key,
    this.size = 36,
    this.iconSize = 18,
    this.background = AppColors.soft,
    this.color = AppColors.text,
  });

  final AppIcons icon;
  final double size;
  final double iconSize;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: AppIcon(icon, size: iconSize, color: color),
    );
  }
}
