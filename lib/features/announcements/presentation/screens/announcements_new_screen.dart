import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../announcements_routes.dart';
import '../widgets/announcements_new/announcements_audience_sheet_widget.dart';
import '../widgets/announcements_new/announcements_new_body.dart';

class AnnouncementsNewScreen extends StatelessWidget {
  const AnnouncementsNewScreen({super.key});

  List<String> get _types => [
        LocaleKeys.announcementsNewAlert.tr(),
        LocaleKeys.announcementsNewEvent.tr(),
        LocaleKeys.announcementsNewMaintenance.tr(),
      ];

  List<AppChoiceData> get _audiences => [
        AppChoiceData(
          icon: AppIcons.users,
          title: LocaleKeys.announcementsNewAllResidents.tr(),
          line: LocaleKeys.announcementsAudienceResidentsCount
              .tr(namedArgs: {'count': '1240'}),
        ),
        AppChoiceData(
          icon: AppIcons.map,
          title: LocaleKeys.announcementsAudienceArea.tr(),
          line: LocaleKeys.announcementsAudienceAreaLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.building,
          title: LocaleKeys.announcementsAudienceBuilding.tr(),
          line: LocaleKeys.announcementsAudienceBuildingLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.keyRound,
          title: LocaleKeys.announcementsAudienceOwners.tr(),
          line: LocaleKeys.announcementsAudienceOwnersLine
              .tr(namedArgs: {'count': '820'}),
        ),
        AppChoiceData(
          icon: AppIcons.user,
          title: LocaleKeys.announcementsAudienceTenants.tr(),
          line: LocaleKeys.announcementsAudienceTenantsLine
              .tr(namedArgs: {'count': '420'}),
        ),
      ];

  void _pickAudience(BuildContext context) {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => AnnouncementsAudienceSheetWidget(
        audiences: _audiences,
        onConfirmPressed: () => Navigator.pop(sheetContext),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.announcementsHomeNew.tr()),
      body: AnnouncementsNewBody(
        types: _types,
        initialTitle: LocaleKeys.announcementsSampleWaterCut.tr(),
        initialText: LocaleKeys.announcementsSampleWaterCutText.tr(),
        audience: LocaleKeys.announcementsNewAllResidents.tr(),
        when: LocaleKeys.announcementsNewNow.tr(),
        onAudiencePressed: () => _pickAudience(context),
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.announcementsNewHint.tr(namedArgs: {'count': '1240'}),
        secondary: AppSecondaryButton(
            label: LocaleKeys.announcementsNewPreview.tr(),
            icon: AppIcons.eye,
            onPressed: () {}),
        primary: AppPrimaryButton(
          label: LocaleKeys.announcementsNewPublish.tr(),
          icon: AppIcons.send,
          onPressed: () => context.go(AnnouncementsRoutes.posts),
        ),
      ),
    );
  }
}
