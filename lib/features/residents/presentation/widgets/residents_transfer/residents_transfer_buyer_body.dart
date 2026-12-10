import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../domain/entities/residents_document_entity.dart';
import '../residents_shared/residents_documents_card_widget.dart';

class ResidentsTransferBuyerBody extends StatelessWidget {
  const ResidentsTransferBuyerBody({
    super.key,
    required this.step,
    required this.name,
    required this.nationalId,
    required this.phone,
    required this.documents,
    this.onDocumentPressed,
  });

  final String step;
  final String name;
  final String nationalId;
  final String phone;
  final List<ResidentsDocumentEntity> documents;
  final ValueChanged<ResidentsDocumentEntity>? onDocumentPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(step, style: AppTextStyles.rowTitle.tint(context.palette.text)),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                    label: LocaleKeys.residentsTransferNameAsId.tr(),
                    icon: AppIcons.user,
                    initialValue: name),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.residentsRegistrationNationalId.tr(),
                  icon: AppIcons.idCard,
                  initialValue: nationalId,
                  keyboardType: TextInputType.number,
                  isLeftToRight: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(14)
                  ],
                ),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.residentsRegistrationPhone.tr(),
                  icon: AppIcons.phone,
                  initialValue: phone,
                  keyboardType: TextInputType.phone,
                  isLeftToRight: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11)
                  ],
                ),
              ],
            ),
          ),
          Gap.h12,
          ResidentsDocumentsCardWidget(
            label: LocaleKeys.residentsTransferBuyerCard.tr(),
            documents: documents,
            onDocumentPressed: onDocumentPressed,
          ),
        ],
      ),
    );
  }
}
