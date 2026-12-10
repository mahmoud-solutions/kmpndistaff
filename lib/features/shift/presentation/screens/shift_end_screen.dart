import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/shift_fact_entity.dart';
import '../../domain/entities/shift_handover_item_entity.dart';
import '../widgets/shift_end/shift_end_actions_widget.dart';
import '../widgets/shift_end/shift_end_body.dart';

class ShiftEndScreen extends StatelessWidget {
  const ShiftEndScreen({super.key, required this.role});

  final StaffRole role;

  List<ShiftFactEntity> get _facts => [
        ShiftFactEntity(number: '128', words: LocaleKeys.shiftFactEntries.tr()),
        ShiftFactEntity(number: '2', words: LocaleKeys.shiftFactRefusals.tr()),
        ShiftFactEntity(number: '42', words: LocaleKeys.shiftFactInside.tr()),
        ShiftFactEntity(number: '1', words: LocaleKeys.shiftFactReports.tr()),
      ];

  List<ShiftHandoverItemEntity> get _items => [
        ShiftHandoverItemEntity(
            icon: AppIcons.car, text: LocaleKeys.shiftSampleTucsonItem.tr()),
        ShiftHandoverItemEntity(
          icon: AppIcons.users,
          text: LocaleKeys.shiftOverstayItem
              .tr(namedArgs: {'count': ltrIsolate('3')}),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.shiftEndTitle.tr()),
      body: ShiftEndBody(
          startTime: '06:00', endTime: '14:00', facts: _facts, items: _items),
      pinned: ShiftEndActionsWidget(
        nextShiftName: LocaleKeys.shiftSampleNextShiftName.tr(),
        onHandOverPressed: () => context.go(AppRoutes.rolePicker),
      ),
    );
  }
}
