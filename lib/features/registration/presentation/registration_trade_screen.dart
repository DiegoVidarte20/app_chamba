import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/trade.dart';
import '../../../core/media/photo_slots.dart';
import '../../../core/media/pick_media.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/photo_grid.dart';
import '../domain/registration_draft.dart';
import 'registration_providers.dart';
import 'widgets/registration_scaffold.dart';

/// Figma: 05 · Registro · Paso 3 Oficio
class RegistrationTradeScreen extends ConsumerWidget {
  const RegistrationTradeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(registrationProvider);
    final notifier = ref.read(registrationProvider.notifier);
    final title = AppText.body(13, weight: FontWeight.w700);

    void toggle(Trade trade) {
      final trades = toggleTrade(draft.trades, trade);
      if (trades == null) {
        showAppSnack(context, 'Máximo 3. Quita uno para elegir otro.');
      } else {
        notifier.edit((d) => d.copyWith(trades: trades));
      }
    }

    Future<void> addPhotos(int slot) async {
      final photos = await pickPhotos(
        context,
        ref,
        max: freeSlots(draft.workPhotos),
      );
      if (photos.isEmpty || !context.mounted) return;
      notifier.edit(
        (d) => d.copyWith(
          workPhotos: fillSlots(d.workPhotos, photos, from: slot),
        ),
      );
    }

    return RegistrationScaffold(
      step: RegistrationStep.trade,
      onContinue: draft.isComplete(RegistrationStep.trade)
          ? () => context.push(AppRoutes.registerExam)
          : null,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(child: Text('¿En qué trabajas?', style: title)),
            Text('1 principal + 2 más', style: AppText.caption),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final trade in Trade.values)
              AppChip(
                trade == draft.trades.firstOrNull
                    ? '★ ${trade.label} · Principal'
                    : trade.label,
                selected: draft.trades.contains(trade),
                onTap: () => toggle(trade),
              ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text('Evidencia de tu trabajo', style: title),
            Text(
              '3 fotos de tus herramientas o trabajos terminados',
              style: AppText.note,
            ),
          ],
        ),
        PhotoGrid(
          slots: draft.workPhotos,
          onAdd: addPhotos,
          onRemove: (slot) => notifier.edit(
            (d) => d.copyWith(workPhotos: clearSlot(d.workPhotos, slot)),
          ),
        ),
      ],
    );
  }
}
