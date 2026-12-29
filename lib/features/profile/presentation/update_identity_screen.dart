import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/media/media_file.dart';
import '../../../core/media/pick_media.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/notice_box.dart';
import '../domain/profile_repository.dart';
import 'profile_providers.dart';
import 'widgets/profile_form_scaffold.dart';

/// Figma: 15d · Actualizar DNI y selfie
class UpdateIdentityScreen extends ConsumerStatefulWidget {
  const UpdateIdentityScreen({super.key});

  @override
  ConsumerState<UpdateIdentityScreen> createState() =>
      _UpdateIdentityScreenState();
}

class _UpdateIdentityScreenState extends ConsumerState<UpdateIdentityScreen> {
  MediaFile? _front;
  MediaFile? _back;
  MediaFile? _selfie;
  bool _sending = false;
  String? _error;

  Future<void> _pick(
    Future<MediaFile?> Function(BuildContext, WidgetRef) pick,
    ValueChanged<MediaFile> save,
  ) async {
    final file = await pick(context, ref);
    if (file != null && mounted) setState(() => save(file));
  }

  Future<void> _send() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(profileProvider.notifier)
          .sendIdentity(front: _front!, back: _back!, selfie: _selfie!);
      if (!mounted) return;
      showAppSnack(context, 'Enviado. Te avisamos por WhatsApp en ~24 h.');
      context.pop();
    } on ProfileException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final approved = ref.watch(profileProvider).value?.approvedOn;
    final steps = [
      (
        icon: AppIcons.user,
        title: 'DNI · frente',
        hint: 'Falta',
        file: _front,
        onTap: () => _pick(pickPhoto, (f) => _front = f),
      ),
      (
        icon: AppIcons.user,
        title: 'DNI · reverso',
        hint: 'Falta',
        file: _back,
        onTap: () => _pick(pickPhoto, (f) => _back = f),
      ),
      (
        icon: AppIcons.cara,
        title: 'Selfie con prueba de vida',
        hint: 'Mueve la cabeza cuando te pidan',
        file: _selfie,
        onTap: () => _pick(pickSelfie, (f) => _selfie = f),
      ),
    ];
    final next = steps.indexWhere((s) => s.file == null);

    return ProfileFormScaffold(
      title: 'DNI y selfie',
      subtitle: approved == null
          ? null
          : 'Actual: aprobado el ${formatDay(approved)}',
      action: 'Enviar a revisión',
      onAction: next == -1 ? _send : null,
      loading: _sending,
      error: _error,
      children: [
        Text(
          'Hazlo si renovaste tu DNI o cambió tu apariencia.',
          style: AppText.note,
        ),
        for (final (i, step) in steps.indexed)
          _Step(
            icon: step.icon,
            title: step.title,
            hint: step.hint,
            ready: step.file != null,
            isNext: i == next,
            onTap: step.onTap,
          ),
        const NoticeBox(
          'Mientras revisamos (~24 h), sigues trabajando con tus documentos '
          'actuales.',
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.icon,
    required this.title,
    required this.hint,
    required this.ready,
    required this.isNext,
    required this.onTap,
  });

  final AppIcons icon;
  final String title;
  final String hint;
  final bool ready;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isNext ? AppColors.accent : AppColors.border,
            width: isNext ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
            child: Row(
              spacing: 10,
              children: [
                Container(
                  width: 58,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ready ? AppColors.successSoft : AppColors.soft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: AppIcon(
                    icon,
                    size: 20,
                    color: ready ? AppColors.success : AppColors.text,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        title,
                        style: AppText.body(13.5, weight: FontWeight.w700),
                      ),
                      Text(
                        ready ? '✓ Foto lista' : hint,
                        style: AppText.body(
                          11.5,
                          weight: FontWeight.w600,
                          color: ready
                              ? AppColors.success
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (ready)
                  Text(
                    'Repetir',
                    style: AppText.body(
                      12,
                      weight: FontWeight.w700,
                    ).copyWith(decoration: TextDecoration.underline),
                  )
                else if (isNext)
                  const AppTag('TOMAR FOTO', tone: AppTagTone.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
