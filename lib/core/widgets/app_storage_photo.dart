import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../di/service_locator.dart';
import '../extensions/context_extensions.dart';
import '../network/storage_files.dart';
import '../presentation/storage_photo_cubit/storage_photo_cubit.dart';
import '../presentation/storage_photo_cubit/storage_photo_state.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import 'app_photo_viewer_screen.dart';
import 'app_pressable.dart';

class AppStoragePhoto extends StatelessWidget {
  const AppStoragePhoto({
    super.key,
    required this.bucket,
    required this.path,
    required this.semanticLabel,
    this.viewerPaths,
    this.aspectRatio = 16 / 10,
  });

  final String bucket;
  final String path;
  final String semanticLabel;
  final List<String>? viewerPaths;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return BlocProvider(
      key: ValueKey('$bucket/$path'),
      create: (_) => StoragePhotoCubit(serviceLocator<StorageFiles>(),
          bucket: bucket, path: path)
        ..getPhotoUrl(),
      child: BlocBuilder<StoragePhotoCubit, StoragePhotoState>(
        builder: (context, state) => AppPressable(
          semanticLabel: semanticLabel,
          onTap: () => openPhotoViewer(context,
              bucket: bucket, paths: viewerPaths ?? [path]),
          builder: (context, pressed) => ClipRRect(
            borderRadius: AppRadii.sheetAll,
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: ColoredBox(
                color: palette.card,
                child: switch (state) {
                  StoragePhotoSuccessState(:final url) => Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Icon(AppIcons.imageOff,
                            color: palette.textSecondary),
                      ),
                    ),
                  StoragePhotoFailureState() => Center(
                      child:
                          Icon(AppIcons.imageOff, color: palette.textSecondary),
                    ),
                  _ => Center(
                      child: CircularProgressIndicator(color: palette.text),
                    ),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
