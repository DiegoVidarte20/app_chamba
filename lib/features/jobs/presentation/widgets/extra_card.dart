import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/job.dart';

/// Ampliación pedida y cómo va.
class ExtraCard extends StatelessWidget {
  const ExtraCard({super.key, required this.extra, required this.clientName});

  final JobExtra extra;
  final String clientName;

  @override
  Widget build(BuildContext context) {
    final (title, note, color) = switch (extra.status) {
      ExtraStatus.pending => (
        'AMPLIACIÓN ENVIADA',
        'Esperando a $clientName…',
        AppColors.warning,
      ),
      ExtraStatus.approved => (
        'AMPLIACIÓN APROBADA',
        '✓ $clientName aprobó',
        AppColors.success,
      ),
      ExtraStatus.rejected => (
        'AMPLIACIÓN RECHAZADA',
        '$clientName no aprobó',
        AppColors.error,
      ),
    };

    return AppCard(
      color: AppColors.soft,
      spacing: 4,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          children: [
            Text(title, style: AppText.overline()),
            Text(
              note,
              style: AppText.body(12, weight: FontWeight.w700, color: color),
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Text(
                extra.concept,
                style: AppText.body(13, weight: FontWeight.w600),
              ),
            ),
            Text(
              '+ ${formatSoles(extra.labor)}',
              style: AppText.body(13, weight: FontWeight.w700),
            ),
          ],
        ),
      ],
    );
  }
}
