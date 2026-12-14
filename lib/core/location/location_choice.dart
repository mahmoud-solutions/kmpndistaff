import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../helpers/helper_functions.dart';
import '../localization/locale_keys.dart';
import '../theme/app_icons.dart';
import '../widgets/app_confirm_sheet_content.dart';
import '../widgets/app_messages.dart';
import 'location_picker_screen.dart';
import 'location_service.dart';
import 'picked_location.dart';

enum _LocationSource { current, map }

Future<PickedLocation?> chooseLocation(
  BuildContext context, {
  PickedLocation? initial,
}) async {
  final source = await showAppFloatingSheet<_LocationSource>(
    context,
    builder: (sheetContext) => AppConfirmSheetContent(
      icon: AppIcons.mapPin,
      title: LocaleKeys.locationChoiceTitle.tr(),
      message: LocaleKeys.locationChoiceLine.tr(),
      confirmLabel: LocaleKeys.locationChoiceCurrent.tr(),
      confirmIcon: AppIcons.locateFixed,
      cancelLabel: LocaleKeys.locationChoiceMap.tr(),
      onConfirm: () => Navigator.pop(sheetContext, _LocationSource.current),
      onCancel: () => Navigator.pop(sheetContext, _LocationSource.map),
    ),
  );
  if (source == null || !context.mounted) return null;
  if (source == _LocationSource.map) {
    return pickLocation(context, initial: initial);
  }
  return currentLocation(context);
}

Future<PickedLocation?> chooseLocationInto(
  BuildContext context,
  TextEditingController controller, {
  PickedLocation? initial,
}) async {
  final picked = await chooseLocation(context, initial: initial);
  if (picked != null) controller.text = picked.label;
  return picked;
}

Future<PickedLocation?> currentLocation(BuildContext context) async {
  context.showAppMessage(LocaleKeys.locationChoiceLocating.tr());
  final (outcome, position) = await LocationService.current();
  if (!context.mounted) return null;
  if (position == null) {
    await showLocationAccessSheet(context, outcome);
    return null;
  }
  final label = await LocationService.addressOf(
          position.latitude, position.longitude) ??
      LocaleKeys.locationChoiceCurrentPlace.tr();
  return PickedLocation(
    latitude: position.latitude,
    longitude: position.longitude,
    label: label,
  );
}

Future<void> showLocationAccessSheet(
  BuildContext context,
  CurrentLocationOutcome outcome,
) async {
  if (outcome == CurrentLocationOutcome.failed ||
      outcome == CurrentLocationOutcome.found) {
    context.showAppMessage(LocaleKeys.locationPickerFailed.tr());
    return;
  }
  final isServiceOff = outcome == CurrentLocationOutcome.serviceOff;
  final isOpening = await showAppConfirmSheet(
    context,
    icon: AppIcons.mapPin,
    title: isServiceOff
        ? LocaleKeys.locationAccessServiceTitle.tr()
        : LocaleKeys.locationAccessPermissionTitle.tr(),
    message: isServiceOff
        ? LocaleKeys.locationAccessServiceLine.tr()
        : LocaleKeys.locationAccessPermissionLine.tr(),
    confirmLabel: LocaleKeys.locationAccessOpenSettings.tr(),
    confirmIcon: AppIcons.settings,
    cancelLabel: LocaleKeys.locationAccessNotNow.tr(),
  );
  if (!isOpening) return;
  if (isServiceOff) {
    await LocationService.openLocationSettings();
  } else {
    await LocationService.openSettings();
  }
}
