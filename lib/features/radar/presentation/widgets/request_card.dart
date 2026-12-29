import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_pill.dart';
import '../../../../core/widgets/app_tag.dart';
import '../../../../core/widgets/trade_icon_box.dart';
import '../../domain/job_request.dart';

/// Solicitud en la lista del Radar.
class RequestCard extends StatelessWidget {
  const RequestCard(this.request, {super.key, required this.onTap});

  final JobRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fixed = request.fixed;

    return Semantics(
      button: true,
      child: Material(
        color: AppColors.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: request.urgent ? AppColors.accent : AppColors.border,
            width: request.urgent ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _tag(),
                      ),
                    ),
                    Text(
                      '${request.distanceKm.toStringAsFixed(1)} km',
                      style: AppText.caption,
                    ),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    TradeIconBox(request.trade),
                    Expanded(child: _titles()),
                    if (fixed != null) _price(fixed),
                  ],
                ),
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Wrap(spacing: 5, runSpacing: 5, children: _pills()),
                    ),
                    Text(
                      fixed != null || request.myOffer != null
                          ? 'Ver ›'
                          : 'Cotizar ›',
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

  Widget _tag() {
    if (request.fixed != null) return const AppTag('PRECIO FIJO');
    final slot = request.slot;
    return slot == null
        ? const AppTag('LO ANTES POSIBLE', tone: AppTagTone.accent)
        : AppTag(
            'PROGRAMADA · ${formatWeekday(slot.day).toUpperCase()}',
            tone: AppTagTone.neutral,
          );
  }

  Widget _titles() {
    final slot = request.slot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(request.title, style: AppText.body(14, weight: FontWeight.w700)),
        Text(
          request.fixed != null && slot != null
              ? '${request.district} · ${slot.short}'
              : '"${request.detail}"',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.note,
        ),
      ],
    );
  }

  Widget _price(FixedPrice fixed) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(formatSoles(fixed.labor), style: AppText.title(17)),
      Text(
        'para ti',
        style: AppText.body(
          10.5,
          weight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    ],
  );

  List<Widget> _pills() {
    final offer = request.myOffer;
    return [
      if (offer != null)
        AppPill('✓ Ofertaste ${formatSoles(offer.labor)}', positive: true),
      if (request.fixed != null) const AppPill('Lo toma el primero'),
      if (request.offers > 0)
        AppPill(request.offers == 1 ? '1 oferta' : '${request.offers} ofertas'),
      if (request.company) const AppPill('Empresa'),
      if (request.wantsInvoice) const AppPill('Pide factura'),
      if (request.guaranteed) const AppPill('Pago garantizado', positive: true),
      if (request.verified && request.fixed == null)
        const AppPill('✓ Verificado', positive: true),
    ];
  }
}
