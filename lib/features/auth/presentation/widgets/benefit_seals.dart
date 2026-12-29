import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_icon.dart';

/// Los tres beneficios para el técnico, en fila y del mismo alto.
class BenefitSeals extends StatelessWidget {
  const BenefitSeals({super.key});

  static const _seals = [
    (AppIcons.regalo, 'Ofertar es gratis'),
    (AppIcons.calendario, 'Cobras cada viernes'),
    (AppIcons.factura, 'Boletas y contabilidad'),
  ];

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          for (final (icon, text) in _seals)
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.soft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 5,
                  children: [
                    AppIcon(icon, size: 18),
                    Text(
                      text,
                      textAlign: TextAlign.center,
                      style: AppText.body(
                        11.5,
                        weight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
