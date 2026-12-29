import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_bottom_action.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_error_text.dart';
import '../../../../core/widgets/app_header.dart';
import '../../domain/registration_draft.dart';

/// Lo que comparten los 5 pasos: encabezado, avance y botón de abajo.
class RegistrationScaffold extends StatelessWidget {
  const RegistrationScaffold({
    super.key,
    required this.step,
    required this.children,
    required this.onContinue,
    this.onBack,
    this.actionLabel = 'Continuar',
    this.trailing,
    this.error,
    this.loading = false,
  });

  final RegistrationStep step;
  final List<Widget> children;

  /// Null deja el botón apagado.
  final VoidCallback? onContinue;

  /// Por defecto vuelve al paso anterior.
  final VoidCallback? onBack;
  final String actionLabel;
  final Widget? trailing;
  final String? error;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(
              title: step.title,
              subtitle: step.subtitle,
              onBack: onBack ?? () => context.pop(),
              trailing: trailing,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: _Progress(step: step),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: children,
                ),
              ),
            ),
            AppBottomAction(
              children: [
                if (error != null) AppErrorText(error!),
                AppButton(
                  label: actionLabel,
                  loading: loading,
                  onPressed: onContinue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.step});

  final RegistrationStep step;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 4,
      children: [
        for (final s in RegistrationStep.values)
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: s.index <= step.index
                    ? AppColors.accent
                    : AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    );
  }
}
