import 'dart:typed_data';

/// Foto o documento que eligió el técnico.
class MediaFile {
  const MediaFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}
