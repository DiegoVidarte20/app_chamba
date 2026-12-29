import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_bottom_action.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_error_text.dart';
import '../../../../core/widgets/app_header.dart';

/// Lo que comparten las pantallas del perfil: encabezado, contenido y, si hay
/// [action], el botón de abajo.
class ProfileFormScaffold extends StatelessWidget {
  const ProfileFormScaffold({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.action,
    this.onAction,
    this.footnote,
    this.error,
    this.loading = false,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final String? action;

  /// Null deja el botón apagado.
  final VoidCallback? onAction;
  final String? footnote;
  final String? error;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: action == null,
        child: Column(
          children: [
            AppHeader(
              title: title,
              subtitle: subtitle,
              onBack: () => context.pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: children,
                ),
              ),
            ),
            if (action != null)
              AppBottomAction(
                children: [
                  if (error != null) AppErrorText(error!),
                  AppButton(
                    label: action!,
                    loading: loading,
                    onPressed: onAction,
                  ),
                  if (footnote != null)
                    Text(
                      footnote!,
                      textAlign: TextAlign.center,
                      style: AppText.note,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
