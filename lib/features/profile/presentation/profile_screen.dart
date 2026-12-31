import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/pricing.dart';
import '../../../core/media/photo_slots.dart';
import '../../../core/media/pick_media.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_icon_box.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_list.dart';
import '../../../core/widgets/app_progress_bar.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/app_toggles.dart';
import '../../../core/widgets/icon_note.dart';
import '../../../core/widgets/photo_grid.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/profile_repository.dart';
import '../domain/technician_profile.dart';
import 'profile_providers.dart';
import 'widgets/profile_avatar.dart';
import 'widgets/profile_scope.dart';

/// Figma: 15 · Mi perfil
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ProfileScope(builder: _Profile.new);
}

class _Profile extends ConsumerWidget {
  const _Profile(this.profile);

  final TechnicianProfile profile;

  Future<void> _logOut(BuildContext context, WidgetRef ref) async {
    final yes = await showConfirmSheet(
      context,
      title: '¿Cerrar sesión?',
      message: 'No te llegarán solicitudes hasta que vuelvas a entrar.',
      confirm: 'Cerrar sesión',
    );
    if (!yes || !context.mounted) return;
    ref.read(sessionProvider.notifier).end();
    context.go(AppRoutes.login);
  }

  void _openNotice(BuildContext context, WidgetRef ref, ProfileNotice notice) {
    ref.read(profileProvider.notifier).markRead(notice);
    context.go(switch (notice.target) {
      NoticeTarget.jobs => AppRoutes.jobs,
      NoticeTarget.earnings => AppRoutes.earnings,
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppHeader(title: 'Mi perfil'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    _Top(profile),
                    if (profile.level != TechnicianLevel.elite) _elite(),
                    _Gallery(profile),
                    if (profile.notices.isNotEmpty)
                      Text('AVISOS', style: AppText.overline()),
                    for (final notice in profile.notices)
                      _NoticeCard(
                        notice,
                        now: now,
                        onTap: () => _openNotice(context, ref, notice),
                      ),
                    _account(context, ref),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _elite() => AppCard(
    spacing: 8,
    children: [
      const _CardTitle(AppIcons.barras, 'Camino a Élite'),
      AppProgressBar(profile.eliteProgress),
      Text(
        'Más de 50 trabajos y puntaje de confiabilidad mayor a 95: recargo '
        'del 10 %.',
        style: AppText.note,
      ),
    ],
  );

  Widget _account(BuildContext context, WidgetRef ref) {
    final reviewing = profile.identityInReview || profile.culInReview;
    final (icon, color, background, detail) = profile.accessRevoked
        ? (
            AppIcons.alerta,
            AppColors.error,
            AppColors.errorSoft,
            'Acceso revocado · no recibes trabajos',
          )
        : reviewing
        ? (
            AppIcons.clock,
            AppColors.warning,
            AppColors.warningSoft,
            'Revisando lo que enviaste',
          )
        : (
            AppIcons.shield,
            AppColors.success,
            AppColors.successSoft,
            'Todo en regla · 6 de 6 · Nuevo RUS',
          );

    return AppListCard(
      children: [
        AppListRow(
          leading: AppIconBox(icon, color: color, background: background),
          title: 'Documentos y SUNAT',
          detail: detail,
          trailing: const AppIcon(
            AppIcons.flecha,
            size: 16,
            color: AppColors.textSecondary,
          ),
          onTap: () => context.push(AppRoutes.documents),
        ),
        AppListRow(
          leading: const AppIconBox(AppIcons.banco),
          title: 'Cuenta para liquidaciones',
          detail: '${profile.account.short} · sin cargo por transferencia',
          trailing: Text(
            'Cambiar',
            style: AppText.body(
              12.5,
              weight: FontWeight.w700,
            ).copyWith(decoration: TextDecoration.underline),
          ),
          onTap: () => context.push(AppRoutes.payoutAccount),
        ),
        Semantics(
          button: true,
          child: InkWell(
            onTap: () => _logOut(context, ref),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
              child: Row(
                spacing: 12,
                children: [
                  const AppIconBox(
                    AppIcons.salir,
                    color: AppColors.error,
                    background: AppColors.errorSoft,
                  ),
                  Expanded(
                    child: Text(
                      'Cerrar sesión',
                      style: AppText.body(
                        14,
                        weight: FontWeight.w700,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Top extends StatelessWidget {
  const _Top(this.profile);

  final TechnicianProfile profile;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        ProfileAvatar(
          initials: profile.initials,
          photo: profile.photo,
          size: 56,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    profile.name,
                    style: AppText.body(16, weight: FontWeight.w700),
                  ),
                  AppTag(profile.level.label, tone: AppTagTone.accent),
                ],
              ),
              Text(
                '★ ${profile.rating} · ${profile.jobs} trabajos',
                style: AppText.note,
              ),
              IconNote(
                [
                  for (final trade in profile.trades) trade.label,
                  profile.zones.first,
                ].join(' · '),
                icon: AppIcons.pin,
                iconSize: 15,
                spacing: 4,
              ),
            ],
          ),
        ),
        AppLink(
          'Editar',
          size: 13,
          onTap: () => context.push(AppRoutes.editProfile),
        ),
      ],
    );
  }
}

class _Gallery extends ConsumerWidget {
  const _Gallery(this.profile);

  final TechnicianProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(profileProvider.notifier);

    Future<void> guard(Future<void> Function() action) async {
      try {
        await action();
      } on ProfileException catch (e) {
        if (context.mounted) showAppSnack(context, e.message);
      }
    }

    Future<void> addPhotos(int slot) async {
      final photos = await pickPhotos(context, ref, max: freeSlots(profile.gallery));
      if (photos.isEmpty) return;
      await guard(() => notifier.addPhotos(photos, slot: slot));
    }

    return AppCard(
      spacing: 8,
      children: [
        _CardTitle(
          AppIcons.cam,
          'Mi galería',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              const AppIcon(
                AppIcons.check,
                size: 14,
                color: AppColors.success,
              ),
              Text(
                '${profile.verifiedWorks} verificados',
                style: AppText.caption,
              ),
            ],
          ),
        ),
        Text(
          'Se agregan solas cuando el cliente lo permite.',
          style: AppText.note,
        ),
        PhotoGrid(
          slots: profile.gallery,
          name: 'trabajo',
          height: 72,
          spacing: 6,
          onAdd: addPhotos,
          onRemove: (slot) => guard(() => notifier.removePhoto(slot)),
        ),
        Column(
          children: [
            for (final work in profile.works)
              Row(
                spacing: 8,
                children: [
                  AppIcon(
                    AppIcons.ojo,
                    size: 16,
                    color: work.visible
                        ? AppColors.text
                        : AppColors.textSecondary.withValues(alpha: 0.4),
                  ),
                  Expanded(
                    child: Text(
                      work.title,
                      style: AppText.body(13, weight: FontWeight.w600),
                    ),
                  ),
                  AppSwitch(
                    value: work.visible,
                    label: 'Mostrar ${work.title}',
                    onChanged: (v) =>
                        guard(() => notifier.setWorkVisible(work, v)),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Título de una tarjeta con su ícono delante.
class _CardTitle extends StatelessWidget {
  const _CardTitle(this.icon, this.title, {this.trailing});

  final AppIcons icon;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        AppIconBox(
          icon,
          size: 32,
          iconSize: 17,
          color: AppColors.accent,
          background: AppColors.accentSoft,
        ),
        Expanded(
          child: Text(title, style: AppText.body(14, weight: FontWeight.w700)),
        ),
        ?trailing,
      ],
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard(this.notice, {required this.now, required this.onTap});

  final ProfileNotice notice;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: notice.read ? null : 'Sin leer',
      child: Material(
        color: notice.read ? AppColors.card : AppColors.soft,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: notice.read ? AppColors.border : AppColors.soft,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                // El mismo ícono de la pestaña que abre.
                AppIconBox(
                  switch (notice.target) {
                    NoticeTarget.jobs => AppIcons.trabajos,
                    NoticeTarget.earnings => AppIcons.wallet,
                  },
                  background: notice.read ? AppColors.soft : AppColors.card,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        notice.title,
                        style: AppText.body(13.5, weight: FontWeight.w700),
                      ),
                      Text(notice.text, style: AppText.body(12, height: 1.4)),
                      Text(formatAgo(notice.time, now), style: AppText.note),
                    ],
                  ),
                ),
                if (!notice.read)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 5),
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
