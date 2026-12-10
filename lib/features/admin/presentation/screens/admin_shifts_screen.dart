import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/admin_gate_shifts_entity.dart';
import '../admin_routes.dart';
import '../widgets/admin_shifts/admin_shifts_body.dart';

class AdminShiftsScreen extends StatelessWidget {
  const AdminShiftsScreen({super.key});

  List<String> get _days => [
        LocaleKeys.adminShiftsWednesday.tr(),
        LocaleKeys.adminShiftsThursday.tr(),
        LocaleKeys.adminShiftsFriday.tr(),
        LocaleKeys.adminShiftsSaturday.tr(),
        LocaleKeys.adminShiftsSunday.tr(),
      ];

  List<AdminGateShiftsEntity> get _gates => [
        AdminGateShiftsEntity(
          id: 'main-gate',
          gateName: LocaleKeys.adminShiftsMainGate.tr(),
          morning: LocaleKeys.adminSampleMahmoudName.tr(),
          evening: LocaleKeys.adminSampleAymanName.tr(),
          night: LocaleKeys.adminSampleHusamName.tr(),
        ),
        AdminGateShiftsEntity(
          id: 'service-gate',
          gateName: LocaleKeys.adminShiftsServiceGate.tr(),
          morning: LocaleKeys.adminSampleEmadName.tr(),
          evening: LocaleKeys.adminSampleAdelName.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminMoreShifts.tr()),
      body: AdminShiftsBody(
        days: _days,
        gates: _gates,
        onCoverPressed: (gate) => context.push(AdminRoutes.cover(gate.id)),
      ),
    );
  }
}
