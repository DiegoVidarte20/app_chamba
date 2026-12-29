import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_icon_box.dart';
import '../../../../core/widgets/app_link.dart';
import '../../../../core/widgets/app_tag.dart';

/// Documento del paso 2: cargado, o con el botón para subirlo.
class DocumentCard extends StatelessWidget {
  const DocumentCard({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.loaded,
    required this.isNext,
    required this.actionLabel,
    required this.onUpload,
    required this.onChange,
    this.help,
  });

  final AppIcons icon;
  final String title;
  final String detail;
  final bool loaded;

  /// El que toca subir ahora: se resalta en naranja.
  final bool isNext;
  final String actionLabel;
  final VoidCallback onUpload;
  final VoidCallback onChange;
  final Widget? help;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderColor: isNext ? AppColors.accent : AppColors.border,
      borderWidth: isNext ? 1.5 : 1,
      children: [
        Row(
          spacing: 10,
          children: [
            AppIconBox(icon),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title,
                    style: AppText.body(14, weight: FontWeight.w700),
                  ),
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.note,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AppTag(
                  loaded ? '✓ CARGADO' : 'FALTA',
                  tone: loaded ? AppTagTone.success : AppTagTone.warning,
                ),
                if (loaded)
                  Semantics(
                    label: title,
                    child: AppLink('Cambiar', onTap: onChange),
                  ),
              ],
            ),
          ],
        ),
        if (!loaded)
          AppButton(
            label: actionLabel,
            small: true,
            style: isNext ? AppButtonStyle.primary : AppButtonStyle.secondary,
            onPressed: onUpload,
          ),
        if (!loaded && help != null) help!,
      ],
    );
  }
}
