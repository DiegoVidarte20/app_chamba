import 'package:flutter/material.dart';

import '../../../../core/domain/trade.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_tag.dart';
import '../../../../core/widgets/trade_icon_box.dart';
import '../../../radar/domain/job_request.dart';
import '../../domain/job.dart';

/// Trabajo del técnico en la lista.
class JobCard extends StatelessWidget {
  const JobCard(this.job, {super.key, required this.onTap});

  final Job job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (tag, tone) = switch (job.stage) {
      _ when job.hasPendingExtra => ('POR APROBAR', AppTagTone.warning),
      JobStage.assigned => (job.stage.tag, AppTagTone.lime),
      JobStage.finished => (job.stage.tag, AppTagTone.success),
      _ => (job.stage.tag, AppTagTone.accent),
    };
    final started =
        job.stage != JobStage.assigned && job.stage != JobStage.finished;

    return _WorkCard(
      trade: job.trade,
      title: job.title,
      detail: '${job.client} · ${job.slot?.short ?? 'lo antes posible'}',
      amount: formatSoles(job.total),
      amountNote: 'para ti',
      tag: AppTag(tag, tone: tone),
      action: started ? 'Continuar ›' : 'Ver detalle ›',
      highlighted: started,
      onTap: onTap,
    );
  }
}

/// Oferta enviada que el cliente aún no responde.
class OfferCard extends StatelessWidget {
  const OfferCard(this.request, {super.key, required this.onTap});

  /// Siempre con [JobRequest.myOffer].
  final JobRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Cuenta también la propia.
    final offers = request.offers + 1;

    return _WorkCard(
      trade: request.trade,
      title: request.title,
      detail:
          '${offers == 1 ? '1 oferta' : '$offers ofertas'} · '
          'el cliente aún no elige',
      amount: formatSoles(request.myOffer!.labor),
      amountNote: 'tu oferta',
      tag: const AppTag('OFERTA ENVIADA', tone: AppTagTone.neutral),
      action: 'Ver oferta ›',
      highlighted: false,
      onTap: onTap,
    );
  }
}

class _WorkCard extends StatelessWidget {
  const _WorkCard({
    required this.trade,
    required this.title,
    required this.detail,
    required this.amount,
    required this.amountNote,
    required this.tag,
    required this.action,
    required this.highlighted,
    required this.onTap,
  });

  final Trade trade;
  final String title;
  final String detail;
  final String amount;
  final String amountNote;
  final Widget tag;
  final String action;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: highlighted ? AppColors.accent : AppColors.border,
            width: highlighted ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              spacing: 10,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    TradeIconBox(trade, size: 40),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            title,
                            style: AppText.body(14, weight: FontWeight.w700),
                          ),
                          Text(detail, style: AppText.note),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(amount, style: AppText.title(15)),
                        Text(
                          amountNote,
                          style: AppText.body(
                            10.5,
                            weight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: tag,
                      ),
                    ),
                    Text(
                      action,
                      style: AppText.body(12.5, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
