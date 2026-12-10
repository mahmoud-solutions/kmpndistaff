import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../localization/locale_keys.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../widgets/app_confirm_sheet_content.dart';
import '../widgets/app_floating_sheet_frame.dart';
import '../widgets/app_undo_toast.dart';

String ltrIsolate(String value) => '\u2066$value\u2069';

String formatThousands(num value) {
  final digits = value.round().abs().toString();
  final buffer = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String formatMoney(num amount) =>
    '${ltrIsolate(formatThousands(amount))} ${LocaleKeys.commonCurrency.tr()}';

String formatTimeRange(String from, String to) => LocaleKeys.commonTimeRange
    .tr(namedArgs: {'from': ltrIsolate(from), 'to': ltrIsolate(to)});

String formatClock(String time) => ltrIsolate(time);

String formatCountdown(int totalSeconds) {
  final safe = totalSeconds < 0 ? 0 : totalSeconds;
  final minutes = safe ~/ 60;
  final seconds = (safe % 60).toString().padLeft(2, '0');
  return ltrIsolate('$minutes:$seconds');
}

String formatPhone(String raw) => ltrIsolate(raw.replaceAll(RegExp(r'\D'), ''));

String formatPhoneEnding(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  final ending =
      digits.length >= 2 ? digits.substring(digits.length - 2) : digits;
  return LocaleKeys.commonPhoneEnding
      .tr(namedArgs: {'digits': ltrIsolate(ending)});
}

String? validateEgyptianMobile(String? value) {
  final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return LocaleKeys.validationPhoneEmpty.tr();
  if (!RegExp(r'^01[0125]\d{8}$').hasMatch(digits)) {
    return LocaleKeys.validationPhoneInvalid.tr();
  }
  return null;
}

String? validateNationalId(String? value) {
  final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return LocaleKeys.validationNationalIdEmpty.tr();
  if (!RegExp(r'^[23]\d{13}$').hasMatch(digits)) {
    return LocaleKeys.validationNationalIdInvalid.tr();
  }
  return null;
}

IconData backArrowIcon(BuildContext context) =>
    context.isRtl ? AppIcons.arrowRight : AppIcons.arrowLeft;

IconData listChevronIcon(BuildContext context) =>
    context.isRtl ? AppIcons.chevronLeft : AppIcons.chevronRight;

IconData shortcutArrowIcon(BuildContext context) =>
    context.isRtl ? AppIcons.arrowUpLeft : AppIcons.arrowUpRight;

String firstLetter(String value) => value.isEmpty ? '' : value.characters.first;

Future<T?> showAppFloatingSheet<T>(BuildContext context,
    {required WidgetBuilder builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    barrierColor: AppColors.overlay,
    elevation: 0,
    builder: (sheetContext) =>
        AppFloatingSheetFrame(child: builder(sheetContext)),
  );
}

Future<bool> showAppConfirmSheet(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String confirmLabel,
  IconData? confirmIcon,
  String? cancelLabel,
}) async {
  final isConfirmed = await showAppFloatingSheet<bool>(
    context,
    builder: (sheetContext) => AppConfirmSheetContent(
      icon: icon,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      confirmIcon: confirmIcon,
      cancelLabel: cancelLabel ?? LocaleKeys.commonCancel.tr(),
      onConfirm: () => Navigator.pop(sheetContext, true),
      onCancel: () => Navigator.pop(sheetContext, false),
    ),
  );
  return isConfirmed ?? false;
}

void showAppUndoToast(BuildContext context,
    {required String message, VoidCallback? onUndo}) {
  final overlay = Overlay.of(context);
  late final OverlayEntry entry;
  Timer? timer;
  void close() {
    timer?.cancel();
    if (entry.mounted) entry.remove();
  }

  entry = OverlayEntry(
    builder: (overlayContext) => PositionedDirectional(
      start: AppSpace.s16,
      end: AppSpace.s16,
      bottom:
          AppSizes.toastBottom + MediaQuery.paddingOf(overlayContext).bottom,
      child: AppUndoToast(
        message: message,
        undoLabel: LocaleKeys.commonUndo.tr(),
        onUndo: onUndo == null
            ? null
            : () {
                close();
                onUndo();
              },
      ),
    ),
  );
  overlay.insert(entry);
  timer = Timer(AppConstants.toastDuration, close);
}

String formatPlate(String letters, String digits) =>
    '$letters ${ltrIsolate(digits)}';

IconData forwardArrowIcon(BuildContext context) =>
    context.isRtl ? AppIcons.arrowLeft : AppIcons.arrowRight;
