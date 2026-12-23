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
import '../../announcements_routes.dart';
import '../../manger/cubits/announcements_new_cubit/announcements_new_cubit.dart';
import '../../manger/cubits/announcements_new_cubit/announcements_new_state.dart';
import 'widgets/announcements_new_view_body.dart';

class AnnouncementsNewScreen extends StatelessWidget {
  const AnnouncementsNewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AnnouncementsNewCubit>();
    return BlocConsumer<AnnouncementsNewCubit, AnnouncementsNewState>(
      listener: (context, state) {
        if (state is AnnouncementsNewFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is AnnouncementsNewSuccessState) {
          context.showAppMessage(state.isScheduled
              ? LocaleKeys.announcementsBackendScheduled.tr()
              : LocaleKeys.announcementsBackendPublished.tr());
          context.go(AnnouncementsRoutes.posts);
        }
      },
      builder: (context, state) {
        final isScheduled = state.sendAt != null;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.announcementsHomeNew.tr()),
          body: const AnnouncementsNewViewBody(),
          pinned: AppPinnedActions(
            explanation: isScheduled
                ? LocaleKeys.announcementsComposeScheduleHint.tr()
                : LocaleKeys.announcementsComposeNowHint.tr(),
            primary: AppPrimaryButton(
              label: isScheduled
                  ? LocaleKeys.announcementsComposeSchedule.tr()
                  : LocaleKeys.announcementsNewPublish.tr(),
              icon: isScheduled ? AppIcons.clock : AppIcons.send,
              isLoading: state is AnnouncementsNewLoadingState,
              onPressed: cubit.postAnnouncement,
            ),
          ),
        );
      },
    );
  }
}
