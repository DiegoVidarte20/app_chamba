import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_message.dart';
import '../../domain/technician_profile.dart';
import '../profile_providers.dart';

/// Carga el perfil y muestra la pantalla cuando está listo.
class ProfileScope extends ConsumerWidget {
  const ProfileScope({super.key, required this.builder});

  final Widget Function(TechnicianProfile profile) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(profileProvider)) {
      AsyncValue(:final value?) => builder(value),
      AsyncError(isLoading: false) => Scaffold(
        body: AppMessage(
          title: 'No pudimos cargar tu perfil',
          detail: 'Revisa tu conexión e inténtalo otra vez.',
          action: 'Reintentar',
          onAction: () => ref.invalidate(profileProvider),
        ),
      ),
      _ => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      ),
    };
  }
}
