import 'package:flutter/material.dart';

import '../../../../core/media/media_file.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

/// Foto del técnico, o sus iniciales.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.initials,
    required this.photo,
    required this.size,
  });

  final String initials;
  final MediaFile? photo;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          color: AppColors.map,
          shape: BoxShape.circle,
        ),
        child: photo == null
            ? Text(
                initials,
                textScaler: TextScaler.noScaling,
                style: AppText.title((size * 0.35).roundToDouble()),
              )
            : Image.memory(
                photo!.bytes,
                width: size,
                height: size,
                fit: BoxFit.cover,
                cacheWidth: (size * 3).round(),
                gaplessPlayback: true,
              ),
      ),
    );
  }
}
