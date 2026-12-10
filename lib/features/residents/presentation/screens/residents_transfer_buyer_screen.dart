import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_flag_scope.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/residents_document_entity.dart';
import '../residents_routes.dart';
import '../widgets/residents_transfer/residents_transfer_buyer_body.dart';

class ResidentsTransferBuyerScreen extends StatelessWidget {
  const ResidentsTransferBuyerScreen({super.key, required this.unitId});

  final String unitId;

  List<ResidentsDocumentEntity> _documents(bool isBackCaptured) => [
        ResidentsDocumentEntity(
          icon: AppIcons.idCard,
          name: LocaleKeys.residentsRecordIdFront.tr(),
          status: LocaleKeys.residentsTransferCapturedNow.tr(),
          isAttached: true,
        ),
        ResidentsDocumentEntity(
          icon: AppIcons.idCard,
          name: LocaleKeys.residentsRecordIdBack.tr(),
          status: isBackCaptured
              ? LocaleKeys.residentsTransferCapturedNow.tr()
              : LocaleKeys.residentsTransferNotCaptured.tr(),
          isAttached: isBackCaptured,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppFlagScope(
      builder: (context, isBackCaptured, onBackCaptured) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsUnitTransfer.tr()),
        body: ResidentsTransferBuyerBody(
          step: LocaleKeys.residentsTransferStep2.tr(),
          name: LocaleKeys.residentsSampleHishamName.tr(),
          nationalId: '29001150101234',
          phone: '01098765432',
          documents: _documents(isBackCaptured),
          onDocumentPressed: (document) {
            if (!document.isAttached) onBackCaptured(true);
          },
        ),
        pinned: AppPinnedActions(
          explanation: isBackCaptured
              ? null
              : LocaleKeys.residentsTransferBuyerHint.tr(),
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsTransferNextContract.tr(),
            icon: forwardArrowIcon(context),
            onPressed: isBackCaptured
                ? () => context.push(ResidentsRoutes.transferContract(unitId))
                : null,
          ),
        ),
      ),
    );
  }
}
