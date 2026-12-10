import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_document_row.dart';

class AdminAddStaffIdPhotoCardWidget extends StatelessWidget {
  const AdminAddStaffIdPhotoCardWidget({
    super.key,
    required this.isFrontCaptured,
    required this.isBackCaptured,
    this.onFrontPressed,
    this.onBackPressed,
  });

  final bool isFrontCaptured;
  final bool isBackCaptured;
  final VoidCallback? onFrontPressed;
  final VoidCallback? onBackPressed;

  String _status(bool isCaptured) => isCaptured
      ? LocaleKeys.adminAddStaffCaptured.tr()
      : LocaleKeys.adminAddStaffNotCaptured.tr();

  @override
  Widget build(BuildContext context) {
    final viewLabel = LocaleKeys.commonView.tr();
    final captureLabel = LocaleKeys.commonCapture.tr();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.adminAddStaffIdPhoto.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppDocumentRow(
            icon: AppIcons.idCard,
            name: LocaleKeys.adminAddStaffIdFront.tr(),
            status: _status(isFrontCaptured),
            isAttached: isFrontCaptured,
            viewLabel: viewLabel,
            captureLabel: captureLabel,
            onView: onFrontPressed ?? () {},
            onCapture: onFrontPressed ?? () {},
          ),
          Gap.h4,
          AppDocumentRow(
            icon: AppIcons.idCard,
            name: LocaleKeys.adminAddStaffIdBack.tr(),
            status: _status(isBackCaptured),
            isAttached: isBackCaptured,
            viewLabel: viewLabel,
            captureLabel: captureLabel,
            onView: onBackPressed ?? () {},
            onCapture: onBackPressed ?? () {},
          ),
        ],
      ),
    );
  }
}
