import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_selectable_selection_card_list.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../domain/entities/residents_document_entity.dart';
import '../residents_shared/residents_documents_card_widget.dart';

class ResidentsTransferContractBody extends StatelessWidget {
  const ResidentsTransferContractBody({
    super.key,
    required this.step,
    required this.types,
    required this.date,
    required this.documents,
  });

  final String step;
  final List<AppChoiceData> types;
  final String date;
  final List<ResidentsDocumentEntity> documents;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(step, style: AppTextStyles.rowTitle.tint(context.palette.text)),
          Gap.h12,
          AppSelectableSelectionCardList(options: types),
          Gap.h12,
          AppCard(
            child: AppTextField(
              label: LocaleKeys.residentsTransferDate.tr(),
              icon: AppIcons.calendar,
              initialValue: date,
            ),
          ),
          Gap.h12,
          ResidentsDocumentsCardWidget(documents: documents),
        ],
      ),
    );
  }
}
