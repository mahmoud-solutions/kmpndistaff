import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/residents_document_entity.dart';
import '../widgets/residents_shared/residents_record_body_widget.dart';

class ResidentsTenantRecordScreen extends StatelessWidget {
  const ResidentsTenantRecordScreen({super.key, required this.unitId});

  final String unitId;

  @override
  Widget build(BuildContext context) {
    final addedOn = LocaleKeys.residentsRecordAddedOn
        .tr(namedArgs: {'date': LocaleKeys.residentsSampleMar28.tr()});
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsRecordTenantTitle.tr()),
      body: ResidentsRecordBodyWidget(
        letter: LocaleKeys.residentsSampleKarimLetter.tr(),
        name: LocaleKeys.residentsSampleKarimName.tr(),
        line: LocaleKeys.residentsSampleKarimTenantLine.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.idCard,
            label: LocaleKeys.residentsRegistrationNationalId.tr(),
            value: LocaleKeys.residentsRecordEndsWith
                .tr(namedArgs: {'digits': ltrIsolate('8821')}),
          ),
          AppInfoLineData(
            icon: AppIcons.phone,
            label: LocaleKeys.residentsRegistrationPhone.tr(),
            value: formatPhone('01223344556'),
          ),
          AppInfoLineData(
            icon: AppIcons.calendar,
            label: LocaleKeys.residentsRecordLeasePeriod.tr(),
            value: LocaleKeys.residentsSampleLeaseRange.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.users,
            label: LocaleKeys.residentsRecordFamilyMembers.tr(),
            value: LocaleKeys.residentsSampleThreeMembers.tr(),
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
            name: LocaleKeys.residentsRecordLeaseContract.tr(),
            status: LocaleKeys.residentsSampleSignedByBoth.tr(),
            isAttached: true,
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsRecordTenantHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsRecordEndLease.tr(),
          icon: AppIcons.logOut,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
