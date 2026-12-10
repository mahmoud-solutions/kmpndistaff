import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/break_type_entity.dart';
import '../widgets/break_time/break_time_actions_widget.dart';
import '../widgets/break_time/break_time_body.dart';
import '../widgets/break_time/break_time_selection_scope_widget.dart';

class BreakScreen extends StatelessWidget {
  const BreakScreen({super.key, required this.role});

  final StaffRole role;

  List<BreakTypeEntity> get _types => [
        BreakTypeEntity(
          icon: AppIcons.moonStar,
          title: LocaleKeys.breakTimePrayer.tr(),
          length: LocaleKeys.breakTimePrayerLength.tr(),
          startLabel: LocaleKeys.breakTimeStartPrayer.tr(),
          endsAt: '12:15',
        ),
        BreakTypeEntity(
          icon: AppIcons.utensils,
          title: LocaleKeys.breakTimeFood.tr(),
          length: LocaleKeys.breakTimeFoodLength.tr(),
          startLabel: LocaleKeys.breakTimeStartFood.tr(),
          endsAt: '12:30',
        ),
        BreakTypeEntity(
          icon: AppIcons.coffee,
          title: LocaleKeys.breakTimeRest.tr(),
          length: LocaleKeys.breakTimeRestLength.tr(),
          startLabel: LocaleKeys.breakTimeStartRest.tr(),
          endsAt: '12:15',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final types = _types;
    return BreakTimeSelectionScopeWidget(
      initialIndex: 1,
      builder: (context, selectedIndex, onSelected) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.breakTimeTitle.tr()),
        body: BreakTimeBody(
          types: types,
          selectedIndex: selectedIndex,
          onSelected: onSelected,
          coverLetter: LocaleKeys.breakTimeSampleCoverLetter.tr(),
          coverName: LocaleKeys.breakTimeSampleCoverName.tr(),
        ),
        pinned: BreakTimeActionsWidget(
          type: types[selectedIndex],
          onStartPressed: () => context.go(role.breakHomeLocation),
        ),
      ),
    );
  }
}
