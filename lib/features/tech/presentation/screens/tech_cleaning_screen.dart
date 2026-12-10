import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/tech_cleaning_item_entity.dart';
import '../widgets/tech_cleaning/tech_cleaning_body.dart';

class TechCleaningScreen extends StatelessWidget {
  const TechCleaningScreen({super.key, required this.taskId});

  final String taskId;

  List<TechCleaningItemEntity> get _items => [
        TechCleaningItemEntity(
            number: 9,
            title: LocaleKeys.techSampleC9.tr(),
            line: LocaleKeys.techSampleC9Line.tr()),
        TechCleaningItemEntity(
            number: 10,
            title: LocaleKeys.techSampleC10.tr(),
            line: LocaleKeys.techSampleC10Line.tr()),
        TechCleaningItemEntity(
            number: 11,
            title: LocaleKeys.techSampleC11.tr(),
            line: LocaleKeys.techSampleC11Line.tr()),
        TechCleaningItemEntity(
          number: 12,
          title: LocaleKeys.techSampleC12.tr(),
          line: LocaleKeys.techSampleC12Line.tr(),
          isPostponed: true,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techCleaningTitle.tr()),
      body: TechCleaningBody(
        placeName: LocaleKeys.techSamplePool.tr(),
        progressLine: LocaleKeys.techCleaningProgress.tr(
          namedArgs: {
            'done': ltrIsolate('8'),
            'total': ltrIsolate('12'),
            'time': formatClock('10:00')
          },
        ),
        items: _items,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.techCleaningHint.tr(),
        primary: AppPrimaryButton(
            label: LocaleKeys.techCleaningFinish.tr(),
            icon: AppIcons.checkCheck),
      ),
    );
  }
}
