import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_snack.dart';
import '../domain/registration_repository.dart';
import 'registration_providers.dart';

/// Figma: 08 · Documentos en revisión
class RegistrationReviewScreen extends ConsumerWidget {
  const RegistrationReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Con read: al salir se borra, y la lista no debe vaciarse a la vista.
    final items = ref.read(reviewProvider) ?? const <ReviewItem>[];

    void exit() {
      context.go(AppRoutes.login);
      ref.read(registrationProvider.notifier).finish();
    }

    // Ya se envió: el botón atrás no regresa a los pasos.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) exit();
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      Center(
                        child: Container(
                          width: 68,
                          height: 68,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.soft,
                            shape: BoxShape.circle,
                          ),
                          child: const AppIcon(AppIcons.shield, size: 30),
                        ),
                      ),
                      Text(
                        'Estamos revisando tus documentos',
                        textAlign: TextAlign.center,
                        style: AppText.title(21, height: 1.2),
                      ),
                      Text(
                        'Te avisamos por WhatsApp en ~24 h',
                        textAlign: TextAlign.center,
                        style: AppText.body(
                          13,
                          weight: FontWeight.w600,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      AppCard(
                        spacing: 12,
                        children: [for (final item in items) _ItemRow(item)],
                      ),
                      Text(
                        'Mientras tanto',
                        style: AppText.body(13, weight: FontWeight.w700),
                      ),
                      const _RulesVideo(),
                    ],
                  ),
                ),
              ),
              AppBottomAction(
                children: [
                  AppButton(
                    label: 'Volver al inicio',
                    style: AppButtonStyle.secondary,
                    onPressed: exit,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow(this.item);

  final ReviewItem item;

  @override
  Widget build(BuildContext context) {
    final ok = item.approved;

    return Row(
      spacing: 10,
      children: [
        AppIcon(
          ok ? AppIcons.check : AppIcons.clock,
          size: 16,
          color: ok ? AppColors.success : AppColors.warning,
        ),
        Expanded(
          child: Text(
            item.title,
            style: AppText.body(
              13.5,
              weight: ok ? FontWeight.w600 : FontWeight.w700,
            ),
          ),
        ),
        Text(
          item.status,
          style: AppText.body(
            12,
            weight: FontWeight.w600,
            color: ok ? AppColors.textSecondary : AppColors.warning,
          ),
        ),
      ],
    );
  }
}

class _RulesVideo extends StatelessWidget {
  const _RulesVideo();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        // TODO: abrir el video cuando exista.
        onTap: () => showAppSnack(context, 'El video estará disponible pronto'),
        child: AppCard(
          children: [
            Row(
              spacing: 12,
              children: [
                Container(
                  width: 76,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const AppIcon(
                    AppIcons.play,
                    size: 20,
                    color: AppColors.onAccent,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        'Las reglas del juego',
                        style: AppText.body(14, weight: FontWeight.w700),
                      ),
                      Text(
                        '3 min · niveles Base y Pro, cómo cobrar',
                        style: AppText.note,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
