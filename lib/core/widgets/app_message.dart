import 'package:flutter/material.dart';

import '../theme/app_text.dart';
import 'app_button.dart';

/// Mensaje centrado para cuando no hay nada que mostrar.
class AppMessage extends StatelessWidget {
  const AppMessage({
    super.key,
    required this.title,
    required this.detail,
    this.action,
    this.onAction,
  });

  final String title;
  final String detail;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          spacing: 6,
          children: [
            Text(title, textAlign: TextAlign.center, style: AppText.title(17)),
            Text(detail, textAlign: TextAlign.center, style: AppText.note),
            if (action != null) ...[
              const SizedBox(height: 6),
              AppButton(
                label: action!,
                small: true,
                expand: false,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
