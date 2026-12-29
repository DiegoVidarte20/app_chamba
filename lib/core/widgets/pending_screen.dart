import 'package:flutter/material.dart';

import '../theme/app_text.dart';
import 'app_header.dart';

/// Relleno de las vistas que todavía no se construyen.
/// Borrar este archivo cuando ninguna ruta lo use.
class PendingScreen extends StatelessWidget {
  const PendingScreen({super.key, required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeader(title: title, onBack: onBack),
            Expanded(
              child: Center(child: Text('En construcción', style: AppText.note)),
            ),
          ],
        ),
      ),
    );
  }
}
