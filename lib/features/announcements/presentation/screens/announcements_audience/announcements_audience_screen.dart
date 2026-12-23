import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_back_row.dart';
import '../../../../../core/widgets/app_messages.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../domain/entities/announcement_audience_entity.dart';
import '../../../helpers/announcements_helpers.dart';
import '../../manger/cubits/announcements_audience_cubit/announcements_audience_cubit.dart';
import '../../manger/cubits/announcements_audience_cubit/announcements_audience_state.dart';
import 'widgets/announcements_audience_view_body.dart';

class AnnouncementsAudienceScreen extends StatelessWidget {
  const AnnouncementsAudienceScreen({super.key});

  AnnouncementAudienceEntity? _pickedAudienceOf(
          AnnouncementsAudienceState state, String languageCode) =>
      state is AnnouncementsAudienceSuccessState
          ? getPickedAudience(
              targets: state.targets,
              kind: state.kind,
              zoneId: state.zoneId,
              buildingId: state.buildingId,
              unitIds: state.unitIds,
              languageCode: languageCode,
            )
          : null;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return BlocBuilder<AnnouncementsAudienceCubit, AnnouncementsAudienceState>(
      builder: (context, state) {
        final audience = _pickedAudienceOf(state, languageCode);
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.announcementsAudienceTitle.tr()),
          body: const AnnouncementsAudienceViewBody(),
          pinned: state is AnnouncementsAudienceSuccessState
              ? AppPinnedActions(
                  explanation: audience == null
                      ? LocaleKeys.announcementsPickPickFirst.tr()
                      : LocaleKeys.announcementsComposeAudienceLine.tr(
                          namedArgs: {'count': '${audience.memberCount}'}),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.announcementsPickConfirm.tr(),
                    icon: AppIcons.check,
                    onPressed: () => audience == null
                        ? context.showAppMessage(
                            LocaleKeys.announcementsPickPickFirst.tr())
                        : context.pop(audience),
                  ),
                )
              : null,
        );
      },
    );
  }
}
