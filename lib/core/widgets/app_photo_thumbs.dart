import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import 'app_pressable.dart';

class AppPhotoThumbs extends StatelessWidget {
  const AppPhotoThumbs({
    super.key,
    required this.photos,
    this.onRemovePressed,
    this.removeLabel,
  });

  final List<Uint8List> photos;
  final ValueChanged<int>? onRemovePressed;
  final String? removeLabel;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        for (var index = 0; index < photos.length; index++)
          _PhotoThumb(
            bytes: photos[index],
            removeLabel: removeLabel,
            onRemovePressed: onRemovePressed == null
                ? null
                : () => onRemovePressed!(index),
          ),
      ],
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb(
      {required this.bytes, this.onRemovePressed, this.removeLabel});

  final Uint8List bytes;
  final VoidCallback? onRemovePressed;
  final String? removeLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final side = AppSpace.s64 + AppSpace.s8;
    return SizedBox(
      width: side,
      height: side,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: AppRadii.tileAll,
              child: Image.memory(bytes, fit: BoxFit.cover),
            ),
          ),
          if (onRemovePressed != null)
            PositionedDirectional(
              top: AppSpace.s4,
              end: AppSpace.s4,
              child: AppPressable(
                onTap: onRemovePressed,
                semanticLabel: removeLabel,
                builder: (context, pressed) => Container(
                  width: AppSizes.smallRoundButton * 0.75,
                  height: AppSizes.smallRoundButton * 0.75,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: pressed ? palette.pressed : palette.card,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(AppIcons.x,
                      size: AppSizes.icon * 0.7, color: palette.iconPlain),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
