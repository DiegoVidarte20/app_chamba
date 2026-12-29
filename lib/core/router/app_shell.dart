import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/jobs/presentation/jobs_providers.dart';
import '../../features/profile/presentation/profile_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/app_count_badge.dart';
import '../widgets/app_icon.dart';

/// Pestañas con la barra inferior de Chamba Pro.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _jobsTab = 1;
  static const _profileTab = 3;

  /// En el mismo orden que las ramas del router.
  static const _tabs = [
    (AppIcons.radar, 'Radar'),
    (AppIcons.trabajos, 'Mis trabajos'),
    (AppIcons.wallet, 'Ingresos'),
    (AppIcons.user, 'Perfil'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobs = ref.watch(jobsProvider).value?.active.length ?? 0;
    final unread = ref.watch(profileProvider).value?.unread ?? 0;

    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.card,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Material(
            type: MaterialType.transparency,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  for (final (i, (icon, label)) in _tabs.indexed)
                    Expanded(
                      child: _Tab(
                        icon: icon,
                        label: label,
                        active: i == shell.currentIndex,
                        badge: switch (i) {
                          _jobsTab => jobs,
                          _profileTab => unread,
                          _ => 0,
                        },
                        badgeLabel: i == _jobsTab ? 'en curso' : 'sin leer',
                        // Tocar la pestaña activa vuelve a su inicio.
                        onTap: () => shell.goBranch(
                          i,
                          initialLocation: i == shell.currentIndex,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.active,
    required this.badge,
    required this.badgeLabel,
    required this.onTap,
  });

  final AppIcons icon;
  final String label;
  final bool active;
  final int badge;
  final String badgeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.text : AppColors.textSecondary;

    return Semantics(
      button: true,
      selected: active,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AppIcon(icon, size: 22, color: color),
                  if (badge > 0)
                    Positioned(
                      left: 14,
                      top: -6,
                      child: Semantics(
                        label: '$badge $badgeLabel',
                        excludeSemantics: true,
                        child: AppCountBadge(badge),
                      ),
                    ),
                ],
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  11,
                  weight: active ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
