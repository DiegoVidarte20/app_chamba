import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_text.dart';
import '../widgets/app_button.dart';
import '../widgets/app_icon.dart';
import '../widgets/app_sheet.dart';
import '../widgets/app_snack.dart';
import 'media_picker.dart';
import 'media_file.dart';

const _maxPdfMegabytes = 5;

/// Pregunta cámara o galería y devuelve la foto, o null si no se eligió.
Future<MediaFile?> pickPhoto(BuildContext context, WidgetRef ref) async {
  final picker = ref.read(mediaPickerProvider);
  final fromCamera = picker.hasCamera ? await _askSource(context) : false;
  if (fromCamera == null || !context.mounted) return null;
  return _guard(context, () => picker.photo(fromCamera: fromCamera));
}

/// Una foto de la cámara, o varias de la galería, hasta [max].
/// Vacío si no se eligió ninguna.
Future<List<MediaFile>> pickPhotos(
  BuildContext context,
  WidgetRef ref, {
  required int max,
}) async {
  final picker = ref.read(mediaPickerProvider);
  final fromCamera = picker.hasCamera ? await _askSource(context) : false;
  if (fromCamera == null || !context.mounted) return const [];
  final photos = await _guard(
    context,
    () async => fromCamera
        ? [?await picker.photo(fromCamera: true)]
        : await picker.photos(max: max),
  );
  return photos ?? const [];
}

/// La selfie va directo a la cámara delantera: no se acepta una de la galería,
/// salvo en equipos sin cámara.
Future<MediaFile?> pickSelfie(BuildContext context, WidgetRef ref) {
  final picker = ref.read(mediaPickerProvider);
  return _guard(
    context,
    () => picker.photo(fromCamera: picker.hasCamera, front: true),
  );
}

Future<MediaFile?> pickPdf(BuildContext context, WidgetRef ref) async {
  final file = await _guard(context, ref.read(mediaPickerProvider).pdf);
  if (file == null || !context.mounted) return file;
  // Algunos celulares dejan elegir otros archivos aunque se pida PDF.
  final isPdf = String.fromCharCodes(file.bytes.take(5)) == '%PDF-';
  if (!isPdf) {
    showAppSnack(context, 'Ese archivo no es un PDF.');
    return null;
  }
  if (file.bytes.length > _maxPdfMegabytes * 1024 * 1024) {
    showAppSnack(context, 'El PDF pesa más de $_maxPdfMegabytes MB.');
    return null;
  }
  return file;
}

Future<T?> _guard<T>(
  BuildContext context,
  Future<T?> Function() pick,
) async {
  try {
    return await pick();
  } on PlatformException {
    if (context.mounted) {
      showAppSnack(context, 'No se pudo abrir. Revisa los permisos de la app.');
    }
    return null;
  }
}

Future<bool?> _askSource(BuildContext context) => showAppSheet<bool>(
  context,
  (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      Text('Añadir foto', style: AppText.title(18)),
      AppButton(
        label: 'Tomar foto',
        icon: AppIcons.cam,
        onPressed: () => Navigator.pop(context, true),
      ),
      AppButton(
        label: 'Elegir de la galería',
        style: AppButtonStyle.secondary,
        onPressed: () => Navigator.pop(context, false),
      ),
    ],
  ),
);
