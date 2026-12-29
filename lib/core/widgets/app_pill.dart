import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Dato corto en una pastilla. En verde si es [positive].
class AppPill extends StatelessWidget {
  const AppPill(this.text, {super.key, this.positive = false});

  final String text;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: positive ? AppColors.successSoft : AppColors.soft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: AppText.body(
          11,
          weight: FontWeight.w600,
          color: positive ? AppColors.success : AppColors.text,
        ),
      ),
    );
  }
}
