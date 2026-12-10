import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_index_scope.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../widgets/facilities_counter/facilities_counter_body.dart';

class FacilitiesCounterScreen extends StatelessWidget {
  const FacilitiesCounterScreen({super.key});

  static const int _capacity = 40;

  @override
  Widget build(BuildContext context) {
    return AppIndexScope(
      initialIndex: 12,
      builder: (context, count, onCountChanged) => AppScaffold(
        surface: AppSurface.dark,
        backRow: AppBackRow(title: LocaleKeys.facilitiesSamplePool.tr()),
        body: FacilitiesCounterBody(
          count: count,
          capacity: _capacity,
          lastEntry: LocaleKeys.facilitiesCounterLastEntry
              .tr(namedArgs: {'time': formatClock('16:42')}),
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.facilitiesCounterHint
              .tr(namedArgs: {'count': '$_capacity'}),
          secondary: AppSecondaryButton(
            label: LocaleKeys.facilitiesCounterCheckOut.tr(),
            icon: AppIcons.minus,
            onPressed: count > 0 ? () => onCountChanged(count - 1) : null,
          ),
          primary: AppPrimaryButton(
            label: LocaleKeys.facilitiesCounterCheckIn.tr(),
            icon: AppIcons.plus,
            onPressed:
                count < _capacity ? () => onCountChanged(count + 1) : null,
          ),
        ),
      ),
    );
  }
}
