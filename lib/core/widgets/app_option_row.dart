import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Opciones cortas del mismo ancho; la elegida va en naranja.
class AppOptionRow<T> extends StatelessWidget {
  const AppOptionRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.spacing = 8,
  });

  final List<(T value, String label)> options;
  final T? selected;
  final ValueChanged<T> onSelected;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: spacing,
      children: [
        for (final (value, label) in options)
          Expanded(child: _option(value, label)),
      ],
    );
  }

  Widget _option(T value, String label) {
    final on = value == selected;

    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? AppColors.accent : AppColors.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: on ? AppColors.accent : AppColors.border,
            width: 1.5,
          ),
        ),
        child: InkWell(
          onTap: () => onSelected(value),
          child: SizedBox(
            height: 40,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: AppText.body(
                    13,
                    weight: on ? FontWeight.w700 : FontWeight.w600,
                    color: on ? AppColors.onAccent : AppColors.text,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
