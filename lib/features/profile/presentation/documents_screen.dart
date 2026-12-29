import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_icon_box.dart';
import '../../../core/widgets/app_list.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_tag.dart';
import '../domain/profile_repository.dart';
import '../domain/technician_profile.dart';
import 'profile_providers.dart';
import 'widgets/profile_form_scaffold.dart';
import 'widgets/profile_scope.dart';

/// Figma: 15c · Documentos y SUNAT
class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) => ProfileScope(builder: _Documents.new);
}

class _Documents extends ConsumerStatefulWidget {
  const _Documents(this.profile);

  final TechnicianProfile profile;

  @override
  ConsumerState<_Documents> createState() => _DocumentsState();
}

class _DocumentsState extends ConsumerState<_Documents> {
  bool _saving = false;

  Future<void> _setAccess({required bool revoked}) async {
    if (_saving) return;
    if (revoked &&
        !await showConfirmSheet(
          context,
          title: '¿Revocar el acceso?',
          message:
              'Dejaremos de emitir tus boletas y de pagar tu cuota. No '
              'recibirás trabajos hasta que vuelvas a autorizar.',
          confirm: 'Sí, revocar',
        )) {
      return;
    }
    if (!mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(profileProvider.notifier).setAccess(revoked: revoked);
    } on ProfileException catch (e) {
      if (mounted) showAppSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final revoked = profile.accessRevoked;
    final approved = formatDay(profile.approvedOn);

    return ProfileFormScaffold(
      title: 'Documentos y SUNAT',
      subtitle: 'Lo que necesitas para trabajar',
      children: [
        _status(revoked),
        Text('IDENTIDAD', style: AppText.overline()),
        AppListCard(
          children: [
            _item(
              AppIcons.user,
              'DNI y selfie',
              profile.identityInReview
                  ? 'Revisamos lo nuevo en ~24 h'
                  : 'Aprobado el $approved',
              reviewing: profile.identityInReview,
              onTap: () => context.push(AppRoutes.updateIdentity),
            ),
            _item(
              AppIcons.documento,
              'Certificado Único Laboral',
              profile.culInReview
                  ? 'Revisamos el nuevo en ~24 h'
                  : 'Vigente · renuévalo cada año',
              reviewing: profile.culInReview,
              onTap: () => context.push(AppRoutes.updateCul),
            ),
          ],
        ),
        Text('SUNAT · NUEVO RUS', style: AppText.overline()),
        AppListCard(
          children: [
            _item(
              AppIcons.banco,
              'RUC 10 · ${profile.ruc}',
              'Activo · Categoría ${profile.rusCategory}',
            ),
            _item(
              AppIcons.moneda,
              'Cuota del mes',
              revoked
                  ? 'Ahora la pagas tú directo a SUNAT'
                  : 'S/ 20 · se paga desde tu liquidación',
              tag: revoked ? 'POR TU CUENTA' : 'AL DÍA',
              off: revoked,
            ),
            _item(
              AppIcons.firma,
              'Mandato de gestión',
              revoked ? 'Lo retiraste' : 'Firmado el $approved',
              tag: revoked ? 'REVOCADO' : 'OK',
              off: revoked,
            ),
            _item(
              AppIcons.candado,
              'Usuario secundario SOL',
              revoked ? 'Sin uso' : 'Guardado en bóveda cifrada',
              tag: revoked ? 'REVOCADO' : 'OK',
              off: revoked,
            ),
          ],
        ),
        AppCard(
          color: AppColors.soft,
          spacing: 4,
          children: [
            Text(
              'Cómo funciona tu régimen',
              style: AppText.body(13.5, weight: FontWeight.w700),
            ),
            Text(
              'Pagas S/ 20 o S/ 50 fijos al mes según tus ventas. Sin IGV ni '
              'retención de pensión. CHAMBA emite tus boletas y paga la cuota '
              'por ti.',
              style: AppText.note,
            ),
          ],
        ),
        if (revoked)
          AppButton(
            label: 'Volver a autorizar',
            loading: _saving,
            onPressed: () => _setAccess(revoked: false),
          )
        else ...[
          Text('ZONA DE CUIDADO', style: AppText.overline()),
          AppCard(
            borderColor: AppColors.error,
            spacing: 8,
            children: [
              Text(
                'Revocar acceso de CHAMBA',
                style: AppText.body(
                  14,
                  weight: FontWeight.w700,
                  color: AppColors.error,
                ),
              ),
              Text(
                'Dejaremos de emitir tus boletas y de pagar tu cuota. No '
                'podrás recibir trabajos hasta volver a autorizar.',
                style: AppText.note,
              ),
              AppButton(
                label: 'Revocar acceso',
                style: AppButtonStyle.danger,
                small: true,
                loading: _saving,
                onPressed: () => _setAccess(revoked: true),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _status(bool revoked) {
    final color = revoked ? AppColors.error : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: revoked ? AppColors.errorSoft : AppColors.successSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        spacing: 10,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: AppIcon(
              revoked ? AppIcons.cerrar : AppIcons.check,
              size: 18,
              color: AppColors.card,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Text(
                  revoked ? 'Acceso revocado' : 'Todo en regla',
                  style: AppText.body(
                    15,
                    weight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  revoked
                      ? 'No puedes recibir trabajos'
                      : '6 de 6 · puedes recibir trabajos',
                  style: AppText.body(
                    12,
                    weight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    AppIcons icon,
    String title,
    String detail, {
    String tag = 'OK',
    bool reviewing = false,
    bool off = false,
    VoidCallback? onTap,
  }) => AppListRow(
    leading: AppIconBox(icon, size: 34, iconSize: 17),
    title: title,
    titleSize: 13.5,
    detail: detail,
    onTap: onTap,
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        AppTag(
          reviewing ? 'REVISANDO' : tag,
          tone: off
              ? AppTagTone.neutral
              : reviewing
              ? AppTagTone.warning
              : AppTagTone.success,
        ),
        if (onTap != null)
          const AppIcon(
            AppIcons.flecha,
            size: 16,
            color: AppColors.textSecondary,
          ),
      ],
    ),
  );
}
