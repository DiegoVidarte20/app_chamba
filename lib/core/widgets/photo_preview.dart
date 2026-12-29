import 'package:flutter/material.dart';

import '../media/media_file.dart';
import '../theme/app_colors.dart';
import 'app_button.dart';
import 'app_icon.dart';
import 'app_icon_button.dart';

/// Muestra la foto en una ventana flotante. Se amplía con dos dedos y se cierra
/// con la X, tocando fuera o con el botón atrás.
///
/// Con [onRemove] lleva abajo el botón "Quitar foto".
Future<void> showPhotoPreview(
  BuildContext context,
  MediaFile photo, {
  VoidCallback? onRemove,
}) async {
  final remove = await showDialog<bool>(
    context: context,
    barrierLabel: 'Cerrar foto',
    builder: (context) =>
        _PhotoPreview(photo: photo, removable: onRemove != null),
  );
  if (remove ?? false) onRemove?.call();
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.photo, required this.removable});

  final MediaFile photo;
  final bool removable;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.card,
      insetPadding: const EdgeInsets.all(24),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                // Para poder cerrarla aunque la foto aún no cargue.
                minHeight: 160,
                maxHeight: MediaQuery.sizeOf(context).height * 0.7,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  InteractiveViewer(
                    maxScale: 4,
                    child: Image.memory(
                      photo.bytes,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      semanticLabel: 'Foto ampliada',
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: AppIconButton(
                      icon: AppIcons.cerrar,
                      tooltip: 'Cerrar foto',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (removable)
            Padding(
              padding: const EdgeInsets.all(14),
              child: AppButton(
                label: 'Quitar foto',
                style: AppButtonStyle.danger,
                onPressed: () => Navigator.pop(context, true),
              ),
            ),
        ],
      ),
    );
  }
}
