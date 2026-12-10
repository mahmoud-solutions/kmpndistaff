import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/residents_document_entity.dart';
import '../widgets/residents_shared/residents_record_body_widget.dart';

class ResidentsOwnerRecordScreen extends StatelessWidget {
  const ResidentsOwnerRecordScreen({super.key, required this.unitId});

  final String unitId;

  @override
  Widget build(BuildContext context) {
    final addedOn = LocaleKeys.residentsRecordAddedOn
        .tr(namedArgs: {'date': LocaleKeys.residentsSampleJan12.tr()});
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsRecordOwnerTitle.tr()),
      body: ResidentsRecordBodyWidget(
        letter: LocaleKeys.residentsSampleNaderLetter.tr(),
        name: LocaleKeys.residentsSampleNaderName.tr(),
        line: LocaleKeys.residentsSampleNaderOwnerLine.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.idCard,
            label: LocaleKeys.residentsRegistrationNationalId.tr(),
            value: LocaleKeys.residentsRecordEndsWith
                .tr(namedArgs: {'digits': ltrIsolate('4417')}),
          ),
          AppInfoLineData(
            icon: AppIcons.phone,
            label: LocaleKeys.residentsRegistrationPhone.tr(),
            value: formatPhone('01001234567'),
          ),
          AppInfoLineData(
            icon: AppIcons.fileText,
            label: LocaleKeys.residentsRecordOwnershipDeed.tr(),
            value: LocaleKeys.residentsSampleFromDeveloper.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.calendar,
            label: LocaleKeys.residentsRecordHandoverDate.tr(),
            value: LocaleKeys.residentsSampleJan12.tr(),
          ),
        ],
        documents: [
          ResidentsDocumentEntity(
            icon: AppIcons.idCard,
            name: LocaleKeys.residentsRecordIdFront.tr(),
            status: addedOn,
            isAttached: true,
          ),
          ResidentsDocumentEntity(
            icon: AppIcons.idCard,
            name: LocaleKeys.residentsRecordIdBack.tr(),
            status: addedOn,
            isAttached: true,
          ),
          ResidentsDocumentEntity(
            icon: AppIcons.fileText,
            name: LocaleKeys.residentsRecordSaleContract.tr(),
            status: LocaleKeys.residentsSampleDeveloperPages.tr(),
            isAttached: true,
          ),
        ],
      ),
    );
  }
}
