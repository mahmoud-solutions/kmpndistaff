import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/admin_log_entry_entity.dart';
import '../widgets/admin_audit/admin_audit_body.dart';

class AdminAuditScreen extends StatelessWidget {
  const AdminAuditScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.adminAuditGates.tr(),
        LocaleKeys.adminAuditMaintenance.tr(),
        LocaleKeys.adminAuditResidents.tr(),
        LocaleKeys.adminAuditFinance.tr(),
      ];

  List<AdminLogEntryEntity> get _entries => [
        AdminLogEntryEntity(
          icon: AppIcons.logIn,
          sentence: LocaleKeys.adminAuditVisitorAllowed.tr(
            namedArgs: {
              'staff': LocaleKeys.adminSampleMahmoudName.tr(),
              'resident': LocaleKeys.adminSampleOmarName.tr()
            },
          ),
          area: LocaleKeys.adminAuditGates.tr(),
          time: formatClock('10:42'),
        ),
        AdminLogEntryEntity(
          icon: AppIcons.circleCheck,
          sentence: LocaleKeys.adminAuditTaskDone
              .tr(namedArgs: {'staff': LocaleKeys.adminSampleTamerName.tr()}),
          area: LocaleKeys.adminAuditMaintenance.tr(),
          time: formatClock('09:10'),
        ),
        AdminLogEntryEntity(
          icon: AppIcons.undo2,
          sentence: LocaleKeys.adminAuditRefundAccepted.tr(
            namedArgs: {
              'staff': LocaleKeys.adminSampleAhmedLotfy.tr(),
              'amount': formatMoney(1500)
            },
          ),
          area: LocaleKeys.adminAuditFinance.tr(),
          time: formatClock('08:55'),
        ),
        AdminLogEntryEntity(
          icon: AppIcons.userCheck,
          sentence: LocaleKeys.adminAuditTenantApproved.tr(
            namedArgs: {
              'staff': LocaleKeys.adminSampleSalma.tr(),
              'tenant': LocaleKeys.adminSampleKarimAdel.tr()
            },
          ),
          area: LocaleKeys.adminAuditResidents.tr(),
          time: formatClock('08:30'),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminMoreAudit.tr()),
      body: AdminAuditBody(filters: _filters, entries: _entries),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
            label: LocaleKeys.adminAuditDownload.tr(),
            icon: AppIcons.download,
            onPressed: () {}),
      ),
    );
  }
}
