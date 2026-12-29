import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../domain/district.dart';

/// Desplegable del distrito, cerrado. Al tocarlo se abre la hoja 03b.
class DistrictField extends StatelessWidget {
  const DistrictField({super.key, required this.district, required this.onTap});

  final District? district;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Distrito donde vives',
      child: Material(
        color: AppColors.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
              child: Row(
                spacing: 10,
                children: [
                  const AppIconBox(AppIcons.pin, size: 30, iconSize: 16),
                  Expanded(
                    child: district == null
                        ? Text(
                            'Elige tu distrito',
                            style: AppText.body(
                              14,
                              color: AppColors.textSecondary,
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                district!.name,
                                style: AppText.body(
                                  14,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                district!.zone.label,
                                style: AppText.body(
                                  11,
                                  weight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                  ),
                  const AppIcon(AppIcons.abajo, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
