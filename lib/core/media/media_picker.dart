import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'media_file.dart';

final mediaPickerProvider = Provider<MediaPicker>((ref) => const MediaPicker());

/// Envuelve la cámara, la galería y los archivos, para poder reemplazarlos en
/// los tests. Todo devuelve null si el usuario cancela.
class MediaPicker {
  const MediaPicker();

  bool get hasCamera => ImagePicker().supportsImageSource(ImageSource.camera);

  /// Con [front] abre la cámara de selfies.
  Future<MediaFile?> photo({
    required bool fromCamera,
    bool front = false,
  }) async {
    final file = await ImagePicker().pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      preferredCameraDevice: front ? CameraDevice.front : CameraDevice.rear,
      // Reducida: pesa menos al subir y el DNI se sigue leyendo.
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    return _read(file);
  }

  /// Varias fotos de la galería, hasta [max].
  Future<List<MediaFile>> photos({required int max}) async {
    // El selector múltiple no admite un máximo de 1.
    if (max < 2) return [?await photo(fromCamera: false)];
    final files = await ImagePicker().pickMultiImage(
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
      limit: max,
    );
    // Algunos celulares no respetan el máximo.
    return [
      for (final file in files.take(max))
        MediaFile(name: file.name, bytes: await file.readAsBytes()),
    ];
  }

  Future<MediaFile?> pdf() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'PDF',
          extensions: ['pdf'],
          mimeTypes: ['application/pdf'],
          uniformTypeIdentifiers: ['com.adobe.pdf'],
        ),
      ],
    );
    return _read(file);
  }

  Future<MediaFile?> _read(XFile? file) async => file == null
      ? null
      : MediaFile(name: file.name, bytes: await file.readAsBytes());
}
