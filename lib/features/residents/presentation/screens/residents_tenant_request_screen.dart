import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_flag_scope.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../domain/entities/residents_document_entity.dart';
import '../residents_routes.dart';
import '../widgets/residents_shared/residents_record_body_widget.dart';

class ResidentsTenantRequestScreen extends StatelessWidget {
  const ResidentsTenantRequestScreen({super.key, required this.requestId});

  final String requestId;

  List<ResidentsDocumentEntity> _documents(bool isLeaseAttached) {
    final sentByOwner = LocaleKeys.residentsTenantRequestSentByOwner.tr();
    return [
      ResidentsDocumentEntity(
        icon: AppIcons.idCard,
        name: LocaleKeys.residentsRecordIdFront.tr(),
        status: sentByOwner,
        isAttached: true,
      ),
      ResidentsDocumentEntity(
        icon: AppIcons.idCard,
        name: LocaleKeys.residentsRecordIdBack.tr(),
        status: sentByOwner,
        isAttached: true,
      ),
      ResidentsDocumentEntity(
        icon: AppIcons.fileText,
        name: LocaleKeys.residentsRecordLeaseContract.tr(),
        status: isLeaseAttached
            ? LocaleKeys.residentsTransferCapturedNow.tr()
            : LocaleKeys.residentsTenantRequestNotUploaded.tr(),
        isAttached: isLeaseAttached,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AppFlagScope(
      builder: (context, isLeaseAttached, onLeaseAttached) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsTenantRequestTitle.tr()),
        body: ResidentsRecordBodyWidget(
          letter: LocaleKeys.residentsSampleKarimLetter.tr(),
          name: LocaleKeys.residentsSampleKarimName.tr(),
          line: LocaleKeys.residentsTenantRequestNewTenantLine.tr(
            namedArgs: {'unit': LocaleKeys.residentsSampleFlat5bName.tr()},
          ),
          facts: [
            AppInfoLineData(
              icon: AppIcons.idCard,
              label: LocaleKeys.residentsRegistrationNationalId.tr(),
              value: LocaleKeys.residentsRecordEndsWith
                  .tr(namedArgs: {'digits': ltrIsolate('8821')}),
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
          documents: _documents(isLeaseAttached),
          onDocumentPressed: (document) {
            if (!document.isAttached) onLeaseAttached(true);
          },
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.residentsTenantRequestHint.tr(
            namedArgs: {'name': LocaleKeys.residentsSampleNaderName.tr()},
          ),
          secondary: AppSecondaryButton(
            label: LocaleKeys.residentsTenantRequestRequestLease.tr(),
            icon: AppIcons.fileQuestion,
            onPressed: () => context.pop(),
          ),
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsTenantRequestApprove.tr(),
            icon: AppIcons.userCheck,
            onPressed: isLeaseAttached
                ? () => context.go(ResidentsRoutes.inbox)
                : null,
          ),
        ),
      ),
    );
  }
}
