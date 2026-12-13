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
import '../../domain/entities/desk_backend_entities.dart';
import '../../domain/entities/desk_lost_item_entity.dart';
import '../desk_routes.dart';
import '../helpers/desk_found_item_texts.dart';
import '../widgets/desk_match/desk_match_body.dart';

class StaffDeskMatchScreen extends StatelessWidget {
  const StaffDeskMatchScreen({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  @override
  Widget build(BuildContext context) {
    final unitText = item.reportUnitName ??
        (item.reportUnitId == null
            ? ''
            : LocaleKeys.deskBackendUnit
                .tr(namedArgs: {'id': '${item.reportUnitId}'}));
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.deskLostMatch.tr()),
      body: DeskMatchBody(
        residentName: item.reporterName ??
            (unitText.isNotEmpty ? unitText : LocaleKeys.deskLostMatch.tr()),
        description: item.reportDescription ??
            item.description ??
            DeskFoundItemTexts.kind(item.what),
        facts: [
          if (unitText.isNotEmpty)
            AppInfoLineData(
              icon: AppIcons.house,
              label: LocaleKeys.deskParcelUnit.tr(),
              value: unitText,
            ),
          if (item.storagePlace case final place? when place.isNotEmpty)
            AppInfoLineData(
              icon: AppIcons.archive,
              label: LocaleKeys.deskFoundItemWhereKept.tr(),
              value: place,
            ),
        ],
        storedItem: DeskLostItemEntity(
          id: item.id,
          icon: AppIcons.archive,
          title: DeskFoundItemTexts.kind(item.what),
          line: [item.description, item.foundAtPlace, item.storagePlace]
              .whereType<String>()
              .where((part) => part.isNotEmpty)
              .join(' · '),
          foundWhen: LocaleKeys.deskBackendHasMatch.tr(),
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
          onPressed: () => context.push(
            DeskRoutes.identity(item.lostReportId ?? item.id),
            extra: item,
          ),
        ),
      ),
    );
  }
}
