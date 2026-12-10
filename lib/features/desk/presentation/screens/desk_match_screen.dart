import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../domain/entities/desk_lost_item_entity.dart';
import '../desk_routes.dart';
import '../widgets/desk_match/desk_match_body.dart';

class DeskMatchScreen extends StatelessWidget {
  const DeskMatchScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.deskLostMatch.tr()),
      body: DeskMatchBody(
        residentName: LocaleKeys.deskSampleHalaName.tr(),
        description: LocaleKeys.deskSampleHalaDescription.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.house,
            label: LocaleKeys.deskParcelUnit.tr(),
            value: LocaleKeys.deskSampleVilla33.tr(),
          ),
        ],
        storedItem: DeskLostItemEntity(
          id: 'blue-bag',
          icon: AppIcons.backpack,
          title: LocaleKeys.deskSampleBlueBag.tr(),
          line: LocaleKeys.deskSampleBlueBagFoundLine.tr(),
          foundWhen: LocaleKeys.deskSampleYesterday.tr(),
        ),
        onStoredItemPressed: () {},
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.deskMatchHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.deskMatchNotIt.tr(),
          icon: AppIcons.x,
          onPressed: () => context.pop(),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskMatchCheckId.tr(),
          icon: AppIcons.idCard,
          onPressed: () => context.push(DeskRoutes.identity(requestId)),
        ),
      ),
    );
  }
}
