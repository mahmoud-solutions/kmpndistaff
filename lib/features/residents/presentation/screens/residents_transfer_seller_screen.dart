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
import '../residents_routes.dart';
import '../widgets/residents_shared/residents_record_body_widget.dart';
import '../widgets/residents_transfer/residents_transfer_step_header_widget.dart';

class ResidentsTransferSellerScreen extends StatelessWidget {
  const ResidentsTransferSellerScreen({super.key, required this.unitId});

  final String unitId;

  @override
  Widget build(BuildContext context) {
    final onFile = LocaleKeys.residentsTransferOnFile.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsUnitTransfer.tr()),
      body: ResidentsRecordBodyWidget(
        header: ResidentsTransferStepHeaderWidget(
          step: LocaleKeys.residentsTransferStep1.tr(),
          title: LocaleKeys.residentsTransferSeller.tr(),
        ),
        letter: LocaleKeys.residentsSampleNaderLetter.tr(),
        name: LocaleKeys.residentsSampleNaderName.tr(),
        line: LocaleKeys.residentsTransferCurrentOwnerLine
            .tr(namedArgs: {'unit': LocaleKeys.residentsSampleFlat5bName.tr()}),
        facts: [
          AppInfoLineData(
            icon: AppIcons.idCard,
            label: LocaleKeys.residentsRegistrationNationalId.tr(),
            value: LocaleKeys.residentsRecordEndsWith
                .tr(namedArgs: {'digits': ltrIsolate('4417')}),
          ),
          AppInfoLineData(
            icon: AppIcons.badgeCheck,
            label: LocaleKeys.residentsTransferClearance.tr(),
            value: LocaleKeys.residentsTransferNoDues.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.keyRound,
            label: LocaleKeys.residentsTransferCurrentTenant.tr(),
            value: LocaleKeys.residentsSampleKarimName.tr(),
          ),
        ],
        documents: [
          ResidentsDocumentEntity(
            icon: AppIcons.idCard,
            name: LocaleKeys.residentsRecordIdFront.tr(),
            status: onFile,
            isAttached: true,
          ),
          ResidentsDocumentEntity(
            icon: AppIcons.idCard,
            name: LocaleKeys.residentsRecordIdBack.tr(),
            status: onFile,
            isAttached: true,
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsTransferSellerHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsTransferNextBuyer.tr(),
          icon: forwardArrowIcon(context),
          onPressed: () => context.push(ResidentsRoutes.transferBuyer(unitId)),
        ),
      ),
    );
  }
}
