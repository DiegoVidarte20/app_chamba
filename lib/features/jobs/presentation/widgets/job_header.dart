import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../domain/job.dart';

/// Cabecera naranja con el cliente, el monto y las etapas.
class JobHeader extends StatelessWidget {
  const JobHeader({super.key, required this.job, required this.onBack});

  final Job job;
  final VoidCallback onBack;

  static const _steps = [
    (JobStage.onTheWay, 'En camino'),
    (JobStage.arrived, 'Llegó'),
    (JobStage.working, 'En trabajo'),
    (JobStage.finished, 'Terminado'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.accent,
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.paddingOf(context).top + 16,
        18,
        14,
      ),
      child: Column(
        spacing: 12,
        children: [
          Row(
            spacing: 10,
            children: [
              IconButton(
                tooltip: 'Volver',
                onPressed: onBack,
                icon: const AppIcon(
                  AppIcons.back,
                  size: 20,
                  color: AppColors.onAccent,
                ),
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(42),
                  minimumSize: const Size.square(42),
                  padding: EdgeInsets.zero,
                  side: const BorderSide(color: AppColors.onAccent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        job.title,
                        style: AppText.title(17, color: AppColors.onAccent),
                      ),
                    ),
                    // Oscuro: el gris de Figma no se lee sobre el naranja.
                    Text(
                      '${job.client} · ${job.address}',
                      style: AppText.body(12, weight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Text(
                formatSoles(job.total),
                style: AppText.title(20, color: AppColors.onAccent),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              for (final (stage, label) in _steps)
                Expanded(child: _step(stage, label)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _step(JobStage stage, String label) {
    final done = job.stage.index >= stage.index;
    final current = job.stage == stage;

    return Semantics(
      selected: current,
      child: Column(
        spacing: 6,
        children: [
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: done
                  ? AppColors.onAccent
                  : AppColors.text.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppText.body(
                10.5,
                weight: current ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
