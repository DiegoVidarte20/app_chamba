import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

/// Dato que no se edita aquí. Por defecto lleva un candado.
class LockedField extends StatelessWidget {
  const LockedField(this.value, {super.key, this.trailing});

  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Row(
        spacing: 8,
        children: [
          Expanded(child: Text(value, style: AppText.body(14))),
          trailing ??
              const AppIcon(
                AppIcons.candado,
                size: 16,
                color: AppColors.textSecondary,
              ),
        ],
      ),
    );
  }
}
