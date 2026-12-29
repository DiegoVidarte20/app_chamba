import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

/// Logo "C" con la etiqueta PRO en la esquina.
class ProLogo extends StatelessWidget {
  const ProLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 76,
        height: 70,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 6,
              child: Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'C',
                  textScaler: TextScaler.noScaling,
                  style: AppText.title(30, color: AppColors.onAccent),
                ),
              ),
            ),
            Positioned(
              left: 44,
              top: 50,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppColors.screen,
                    width: 2,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  ),
                ),
                child: Text(
                  'PRO',
                  textScaler: TextScaler.noScaling,
                  style: AppText.body(
                    10,
                    weight: FontWeight.w800,
                    color: AppColors.onBrand,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
