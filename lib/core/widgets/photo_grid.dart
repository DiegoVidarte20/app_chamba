import 'package:flutter/material.dart';

import '../media/media_file.dart';
import '../media/photo_slots.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';
import 'dashed_border.dart';
import 'photo_preview.dart';

/// Fila de cuadros para fotos. Cada cuadro libre tiene su propio +.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid({
    super.key,
    required this.slots,
    required this.onAdd,
    required this.onRemove,
    this.name = 'foto',
    this.height = 84,
    this.spacing = 8,
  });

  final PhotoSlots slots;

  /// Reciben la posición del cuadro.
  final ValueChanged<int> onAdd;
  final ValueChanged<int> onRemove;

  /// Cómo se nombra cada una al leerla: "foto 1", "trabajo 1".
  final String name;
  final double height;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: [
          for (final (i, photo) in slots.indexed)
            Expanded(
              child: photo == null
                  ? _EmptySlot(number: i + 1, onTap: () => onAdd(i))
                  : PhotoTile(
                      photo: photo,
                      label: '$name ${i + 1}',
                      onRemove: () => onRemove(i),
                    ),
            ),
        ],
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot({required this.number, required this.onTap});

  final int number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Añadir foto $number',
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('photo_slot_$number'),
          onTap: onTap,
          child: const CustomPaint(
            painter: DashedBorder(AppColors.textSecondary),
            child: Center(child: AppIcon(AppIcons.mas, size: 18)),
          ),
        ),
      ),
    );
  }
}

/// Miniatura: al tocarla se amplía. Con [onRemove], ahí mismo se puede quitar.
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    super.key,
    required this.photo,
    required this.label,
    this.onRemove,
  });

  final MediaFile photo;

  /// Cómo se nombra al leerla: "foto 1", "foto del antes".
  final String label;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: AppColors.map,
            child: Image.memory(
              photo.bytes,
              fit: BoxFit.cover,
              cacheWidth: 400,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
          Semantics(
            button: true,
            label: 'Ver $label',
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: () =>
                    showPhotoPreview(context, photo, onRemove: onRemove),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Recuadro punteado para añadir una foto.
class AddPhotoButton extends StatelessWidget {
  const AddPhotoButton({
    super.key,
    required this.onTap,
    required this.label,
  });

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Añadir foto',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: CustomPaint(
            painter: const DashedBorder(AppColors.textSecondary),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                const AppIcon(AppIcons.cam, size: 18),
                Text(label, style: AppText.body(12, weight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
