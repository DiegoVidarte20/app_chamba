import 'media_file.dart';

/// Cuadros para fotos: uno por posición, null si está libre.
typedef PhotoSlots = List<MediaFile?>;

int freeSlots(PhotoSlots slots) => slots.where((s) => s == null).length;

/// Pone [photos] desde el cuadro [from] y sigue por los demás libres.
PhotoSlots fillSlots(
  PhotoSlots slots,
  List<MediaFile> photos, {
  required int from,
}) {
  final order = [
    for (var i = 0; i < slots.length; i++) (from + i) % slots.length,
  ].where((i) => slots[i] == null).toList();
  final filled = [...slots];
  for (var i = 0; i < photos.length && i < order.length; i++) {
    filled[order[i]] = photos[i];
  }
  return filled;
}

PhotoSlots clearSlot(PhotoSlots slots, int slot) => [...slots]..[slot] = null;
