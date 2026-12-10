import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/residents_document_entity.dart';
import '../residents_routes.dart';
import '../widgets/residents_transfer/residents_transfer_contract_body.dart';

class ResidentsTransferContractScreen extends StatelessWidget {
  const ResidentsTransferContractScreen({super.key, required this.unitId});

  final String unitId;

  List<AppChoiceData> get _types => [
        AppChoiceData(
          icon: AppIcons.fileSignature,
          title: LocaleKeys.residentsTransferSaleContract.tr(),
          line: LocaleKeys.residentsTransferSaleContractLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.building2,
          title: LocaleKeys.residentsTransferAssignment.tr(),
          line: LocaleKeys.residentsTransferAssignmentLine.tr(),
        ),
      ];

  Future<void> _confirm(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.repeat,
      title: LocaleKeys.residentsTransferConfirmTitle.tr(
        namedArgs: {
          'unit': LocaleKeys.residentsSampleFlat5bName.tr(),
          'name': LocaleKeys.residentsSampleHishamName.tr()
        },
      ),
      message: LocaleKeys.residentsTransferConfirmLine.tr(
        namedArgs: {
          'date': LocaleKeys.residentsSampleNov1.tr(),
          'seller': LocaleKeys.residentsSampleNaderName.tr(),
          'tenant': LocaleKeys.residentsSampleKarimName.tr(),
        },
      ),
      confirmLabel: LocaleKeys.residentsTransferConfirm.tr(),
      confirmIcon: AppIcons.check,
      cancelLabel: LocaleKeys.commonBack.tr(),
    );
    if (isConfirmed && context.mounted) {
      context.go(ResidentsRoutes.unit(unitId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsUnitTransfer.tr()),
      body: ResidentsTransferContractBody(
        step: LocaleKeys.residentsTransferStep3.tr(),
        types: _types,
        date: LocaleKeys.residentsSampleNov1.tr(),
        documents: [
          ResidentsDocumentEntity(
            icon: AppIcons.fileText,
            name: LocaleKeys.residentsRecordSaleContract.tr(),
            status: LocaleKeys.residentsTransferContractCaptured.tr(),
            isAttached: true,
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsTransferContractHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsTransferReview.tr(),
          icon: AppIcons.listChecks,
          onPressed: () => _confirm(context),
        ),
      ),
    );
  }
}
