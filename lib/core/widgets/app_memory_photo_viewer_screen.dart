import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../localization/locale_keys.dart';
import '../theme/app_dimensions.dart';
import 'app_back_row.dart';
import 'app_scaffold.dart';

Future<void> openMemoryPhotoViewer(BuildContext context,
        {required Uint8List photoBytes}) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AppMemoryPhotoViewerScreen(photoBytes: photoBytes),
      ),
    );

class AppMemoryPhotoViewerScreen extends StatelessWidget {
  const AppMemoryPhotoViewerScreen({super.key, required this.photoBytes});

  final Uint8List photoBytes;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      isScrollable: false,
      backRow: AppBackRow(title: LocaleKeys.photoViewerTitle.tr()),
      body: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
            AppSpace.s16, AppSpace.s8, AppSpace.s16, AppSpace.s32),
        child: Container(
          decoration: BoxDecoration(
            color: context.palette.card,
            borderRadius: AppRadii.sheetAll,
          ),
          clipBehavior: Clip.antiAlias,
          child: InteractiveViewer(
            maxScale: 4,
            child: Image.memory(photoBytes, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
