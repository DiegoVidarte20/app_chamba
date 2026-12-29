import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/media/media_file.dart';
import '../../../core/media/pick_media.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/open_url.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_icon_box.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/dashed_border.dart';
import '../domain/profile_repository.dart';
import '../domain/technician_profile.dart';
import 'profile_providers.dart';
import 'widgets/profile_form_scaffold.dart';
import 'widgets/profile_scope.dart';

/// Figma: 15e · Actualizar Certificado Único Laboral
class UpdateCulScreen extends StatelessWidget {
  const UpdateCulScreen({super.key});

  @override
  Widget build(BuildContext context) => ProfileScope(builder: _Cul.new);
}

class _Cul extends ConsumerStatefulWidget {
  const _Cul(this.profile);

  final TechnicianProfile profile;

  @override
  ConsumerState<_Cul> createState() => _CulState();
}

class _CulState extends ConsumerState<_Cul> {
  /// Página oficial del trámite.
  static final _portal = Uri.https(
    'www.gob.pe',
    '/47089-obtener-tu-certificado-unico-laboral-cul',
  );

  MediaFile? _pdf;
  bool _sending = false;
  String? _error;

  Future<void> _pick() async {
    final pdf = await pickPdf(context, ref);
    if (pdf != null && mounted) setState(() => _pdf = pdf);
  }

  Future<void> _openPortal() async {
    if (!await openUrl(_portal) && mounted) {
      showAppSnack(context, 'No se pudo abrir el portal.');
    }
  }

  Future<void> _send() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(profileProvider.notifier).sendCul(_pdf!);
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
    final profile = widget.profile;

    return ProfileFormScaffold(
      title: 'Certificado Único Laboral',
      subtitle: 'Renuévalo cada año',
      action: 'Enviar a revisión',
      onAction: _pdf == null ? null : _send,
      loading: _sending,
      error: _error,
      children: [
        AppCard(
          children: [
            Row(
              spacing: 10,
              children: [
                const AppIconBox(AppIcons.documento, size: 40, iconSize: 19),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        profile.culName,
                        style: AppText.body(13.5, weight: FontWeight.w700),
                      ),
                      Text(
                        'Subido el ${formatDay(profile.approvedOn)}',
                        style: AppText.note,
                      ),
                    ],
                  ),
                ),
                const AppTag('VIGENTE', tone: AppTagTone.success),
              ],
            ),
          ],
        ),
        Text(
          'Subir uno nuevo',
          style: AppText.body(13, weight: FontWeight.w700),
        ),
        _uploadBox(),
        AppCard(
          color: AppColors.soft,
          spacing: 5,
          children: [
            Text(
              '¿Cómo lo saco?',
              style: AppText.body(13.5, weight: FontWeight.w700),
            ),
            Text(
              'Es gratis en el portal del Ministerio de Trabajo con tu DNI. '
              'Incluye antecedentes policiales, penales y judiciales.',
              style: AppText.note,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: AppLink('Ir al portal ›', onTap: _openPortal),
            ),
          ],
        ),
      ],
    );
  }

  Widget _uploadBox() {
    final pdf = _pdf;

    return Semantics(
      button: true,
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _pick,
          child: CustomPaint(
            painter: DashedBorder(
              pdf == null ? AppColors.textSecondary : AppColors.success,
              radius: 14,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 120),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 4,
                  children: [
                    AppIcon(
                      pdf == null ? AppIcons.subir : AppIcons.documento,
                      size: 26,
                      color: pdf == null ? AppColors.text : AppColors.success,
                    ),
                    Text(
                      pdf?.name ?? 'Toca para subir el PDF',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(13, weight: FontWeight.w700),
                    ),
                    Text(
                      pdf == null ? 'Máx. 5 MB' : 'Toca para cambiarlo',
                      style: AppText.note,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
