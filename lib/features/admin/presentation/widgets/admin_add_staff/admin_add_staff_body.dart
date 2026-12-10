import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_text_field.dart';
import 'admin_add_staff_id_photo_card_widget.dart';

class AdminAddStaffBody extends StatelessWidget {
  const AdminAddStaffBody({
    super.key,
    required this.name,
    required this.phone,
    required this.nationalId,
    required this.isFrontCaptured,
    required this.isBackCaptured,
    this.onFrontPressed,
    this.onBackPressed,
  });

  final String name;
  final String phone;
  final String nationalId;
  final bool isFrontCaptured;
  final bool isBackCaptured;
  final VoidCallback? onFrontPressed;
  final VoidCallback? onBackPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                    label: LocaleKeys.adminAddStaffName.tr(),
                    icon: AppIcons.user,
                    initialValue: name),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.adminAddStaffPhone.tr(),
                  icon: AppIcons.phone,
                  initialValue: phone,
                  keyboardType: TextInputType.phone,
                  isLeftToRight: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11)
                  ],
                ),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.adminAddStaffNationalId.tr(),
                  icon: AppIcons.idCard,
                  initialValue: nationalId,
                  keyboardType: TextInputType.number,
                  isLeftToRight: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(14)
                  ],
                ),
              ],
            ),
          ),
          Gap.h12,
          AdminAddStaffIdPhotoCardWidget(
            isFrontCaptured: isFrontCaptured,
            isBackCaptured: isBackCaptured,
            onFrontPressed: onFrontPressed,
            onBackPressed: onBackPressed,
          ),
        ],
      ),
    );
  }
}
