import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../di/service_locator.dart';
import '../extensions/context_extensions.dart';
import '../helpers/helper_functions.dart';
import '../localization/locale_keys.dart';
import '../network/storage_files.dart';
import '../presentation/selection_cubit.dart';
import '../result/result.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';
import 'app_back_row.dart';
import 'app_load_view.dart';
import 'app_scaffold.dart';

Future<void> openPhotoViewer(
  BuildContext context, {
  required String bucket,
  required List<String> paths,
}) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AppPhotoViewerScreen(bucket: bucket, paths: paths),
      ),
    );

class AppPhotoViewerScreen extends StatelessWidget {
  const AppPhotoViewerScreen({
    super.key,
    required this.bucket,
    required this.paths,
  });

  final String bucket;
  final List<String> paths;

  ResultFuture<List<String>> _loadUrls() => runAndCatchFailure(
        () => Future.wait([
          for (final path in paths)
            serviceLocator<StorageFiles>().signedUrl(bucket: bucket, path: path),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.photoViewerTitle.tr());
    return AppLoadView<List<String>>(
      load: _loadUrls,
      backRow: backRow,
      builder: (context, urls, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, index) {
            final palette = context.palette;
            return AppScaffold(
              isScrollable: false,
              backRow: AppBackRow(
                title: urls.length > 1
                    ? ltrIsolate('${index + 1} / ${urls.length}')
                    : LocaleKeys.photoViewerTitle.tr(),
              ),
              body: PageView.builder(
                itemCount: urls.length,
                onPageChanged: context.read<SelectionCubit>().select,
                itemBuilder: (context, page) => Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                      AppSpace.s16, AppSpace.s8, AppSpace.s16, AppSpace.s32),
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: AppRadii.sheetAll,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InteractiveViewer(
                    maxScale: 4,
                    child: Image.network(
                      urls[page],
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) =>
                          progress == null
                              ? child
                              : Center(
                                  child: CircularProgressIndicator(
                                    color: palette.text,
                                  ),
                                ),
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(AppIcons.imageOff,
                                size: AppSpace.s40,
                                color: palette.textSecondary),
                            Gap.h8,
                            Text(
                              LocaleKeys.photoViewerFailed.tr(),
                              style: AppTextStyles.secondary
                                  .tint(palette.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
