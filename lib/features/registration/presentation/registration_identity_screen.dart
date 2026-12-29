import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/media/pick_media.dart';
import '../../../core/media/media_file.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_sheet.dart';
import '../domain/registration_draft.dart';
import 'registration_providers.dart';
import 'widgets/document_card.dart';
import 'widgets/registration_scaffold.dart';

/// Figma: 04 · Registro · Paso 2 Identidad
class RegistrationIdentityScreen extends ConsumerWidget {
  const RegistrationIdentityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(registrationProvider);
    final notifier = ref.read(registrationProvider.notifier);
    final files = draft.files;

    Future<void> upload(
      IdentityFile kind,
      Future<MediaFile?> Function(BuildContext, WidgetRef) pick,
    ) async {
      final file = await pick(context, ref);
      if (file == null || !context.mounted) return;
      notifier.edit((d) => d.copyWith(files: {...d.files, kind: file}));
    }

    void remove(Set<IdentityFile> kinds) => notifier.edit(
      (d) => d.copyWith(
        files: {
          for (final entry in d.files.entries)
            if (!kinds.contains(entry.key)) entry.key: entry.value,
        },
      ),
    );

    // El DNI se pide de a un lado: primero el frente.
    final dniSide = files.containsKey(IdentityFile.dniFront)
        ? IdentityFile.dniBack
        : IdentityFile.dniFront;
    final hasDni = files.containsKey(dniSide);
    final selfie = files[IdentityFile.selfie];
    final cul = files[IdentityFile.cul];

    return RegistrationScaffold(
      step: RegistrationStep.identity,
      onContinue: draft.isComplete(RegistrationStep.identity)
          ? () => context.push(AppRoutes.registerTrade)
          : null,
      children: [
        Text(
          'Validamos tu identidad y antecedentes con 3 documentos.',
          style: AppText.note,
        ),
        DocumentCard(
          icon: AppIcons.user,
          title: 'DNI por ambos lados',
          detail: hasDni
              ? 'Frente y reverso'
              : dniSide == IdentityFile.dniFront
              ? 'Primero el frente'
              : 'Frente listo, falta el reverso',
          loaded: hasDni,
          isNext: !hasDni,
          actionLabel: dniSide == IdentityFile.dniFront
              ? 'Subir frente'
              : 'Subir reverso',
          onUpload: () => upload(dniSide, pickPhoto),
          onChange: () =>
              remove(const {IdentityFile.dniFront, IdentityFile.dniBack}),
        ),
        DocumentCard(
          icon: AppIcons.cam,
          title: 'Selfie con prueba de vida',
          detail: selfie?.name ?? 'Con buena luz y sin lentes',
          loaded: selfie != null,
          isNext: hasDni && selfie == null,
          actionLabel: 'Tomar selfie',
          onUpload: () => upload(IdentityFile.selfie, pickSelfie),
          onChange: () => upload(IdentityFile.selfie, pickSelfie),
        ),
        DocumentCard(
          icon: AppIcons.documento,
          title: 'Certificado Único Laboral',
          detail: cul?.name ?? 'PDF · incluye antecedentes',
          loaded: cul != null,
          isNext: hasDni && selfie != null && cul == null,
          actionLabel: 'Subir PDF',
          onUpload: () => upload(IdentityFile.cul, pickPdf),
          onChange: () => upload(IdentityFile.cul, pickPdf),
          help: Align(
            alignment: Alignment.centerLeft,
            child: AppLink(
              '¿Cómo lo saco? Es gratis ›',
              onTap: () => showInfoSheet(
                context,
                title: 'Certificado Único Laboral',
                lines: const [
                  'Es gratis en el portal del Ministerio de Trabajo con tu '
                      'DNI. Incluye antecedentes policiales, penales y '
                      'judiciales.',
                  'Descárgalo en PDF y súbelo aquí. Máximo 5 MB.',
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
