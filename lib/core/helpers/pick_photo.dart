import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

import '../localization/locale_keys.dart';
import '../theme/app_icons.dart';
import '../widgets/app_confirm_sheet_content.dart';
import '../widgets/app_messages.dart';
import 'helper_functions.dart';

enum PickPhotoOutcome { picked, cancelled, failed }

Future<(PickPhotoOutcome, Uint8List?)> pickPhotoBytes(
    BuildContext context) async {
  final source = await showAppFloatingSheet<ImageSource>(
    context,
    builder: (sheetContext) => AppConfirmSheetContent(
      icon: AppIcons.camera,
      title: LocaleKeys.photoSourceTitle.tr(),
      message: LocaleKeys.photoSourceLine.tr(),
      confirmLabel: LocaleKeys.photoSourceCamera.tr(),
      confirmIcon: AppIcons.camera,
      cancelLabel: LocaleKeys.photoSourceGallery.tr(),
      onConfirm: () => Navigator.pop(sheetContext, ImageSource.camera),
      onCancel: () => Navigator.pop(sheetContext, ImageSource.gallery),
    ),
  );
  if (source == null) return (PickPhotoOutcome.cancelled, null);
  try {
    final photo = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 70,
    );
    if (photo == null) return (PickPhotoOutcome.cancelled, null);
    return (PickPhotoOutcome.picked, await photo.readAsBytes());
  } catch (_) {
    return (PickPhotoOutcome.failed, null);
  }
}

Future<Uint8List?> attachPhoto(BuildContext context) async {
  final (outcome, bytes) = await pickPhotoBytes(context);
  if (outcome == PickPhotoOutcome.failed && context.mounted) {
    context.showAppMessage(LocaleKeys.photoSourceFailed.tr());
  }
  return outcome == PickPhotoOutcome.picked ? bytes : null;
}
