import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_button.dart';

/// Hoja inferior con el estilo de la app. Sube con el teclado.
///
/// Con [draggable] en falso no se cierra al arrastrarla: ese gesto no respeta
/// PopScope.
Future<T?> showAppSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool draggable = true,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  useRootNavigator: true,
  backgroundColor: AppColors.card,
  enableDrag: draggable,
  showDragHandle: draggable,
  builder: (context) => Padding(
    padding: EdgeInsets.only(
      bottom: MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(18, draggable ? 0 : 22, 18, 16),
        child: builder(context),
      ),
    ),
  ),
);

/// Hoja con un texto de ayuda. Con [numbered] las líneas son pasos.
Future<void> showInfoSheet(
  BuildContext context, {
  required String title,
  required List<String> lines,
  bool numbered = false,
}) => showAppSheet<void>(
  context,
  (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      Text(title, style: AppText.title(18)),
      for (final (i, line) in lines.indexed)
        Text(
          numbered ? '${i + 1}. $line' : line,
          style: AppText.body(13.5, height: 1.45),
        ),
      const SizedBox(height: 4),
      AppButton(label: 'Entendido', onPressed: () => Navigator.pop(context)),
    ],
  ),
);

/// Pide confirmar algo delicado. Cerrar la hoja es un "no".
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirm,
}) async =>
    await showAppSheet<bool>(
      context,
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(title, style: AppText.title(18)),
          Text(message, style: AppText.note),
          const SizedBox(height: 4),
          AppButton(
            label: confirm,
            style: AppButtonStyle.danger,
            onPressed: () => Navigator.pop(context, true),
          ),
          AppButton(
            label: 'Volver',
            style: AppButtonStyle.secondary,
            onPressed: () => Navigator.pop(context, false),
          ),
        ],
      ),
    ) ??
    false;
