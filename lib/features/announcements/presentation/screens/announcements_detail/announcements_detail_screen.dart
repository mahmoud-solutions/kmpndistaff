import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_back_row.dart';
import '../../../../../core/widgets/app_messages.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../helpers/announcements_helpers.dart';
import '../../manger/cubits/announcements_detail_cubit/announcements_detail_cubit.dart';
import '../../manger/cubits/announcements_detail_cubit/announcements_detail_state.dart';
import 'widgets/announcements_detail_view_body.dart';

class AnnouncementsDetailScreen extends StatelessWidget {
  const AnnouncementsDetailScreen({super.key});

  Future<void> _confirmPublish(BuildContext context, String title) async {
    final cubit = context.read<AnnouncementsDetailCubit>();
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.send,
      title: title,
      message: LocaleKeys.announcementsBackendPublishNowQuestion.tr(),
      confirmLabel: LocaleKeys.announcementsBackendPublishNow.tr(),
      confirmIcon: AppIcons.send,
    );
    if (isConfirmed) cubit.putPublished();
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return BlocConsumer<AnnouncementsDetailCubit, AnnouncementsDetailState>(
      listener: (context, state) {
        if (state is AnnouncementsDetailPublishFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is AnnouncementsDetailPublishSuccessState) {
          context.showAppMessage(LocaleKeys.announcementsBackendPublished.tr());
          context.pop(true);
        }
      },
      builder: (context, state) {
        final detail = state.detail;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.announcementsDetailTitle.tr()),
          body: const AnnouncementsDetailViewBody(),
          pinned: detail == null || getIsAnnouncementPublished(detail)
              ? null
              : AppPinnedActions(
                  primary: AppPrimaryButton(
                    label: LocaleKeys.announcementsBackendPublishNow.tr(),
                    icon: AppIcons.send,
                    isLoading: state is AnnouncementsDetailPublishLoadingState,
                    onPressed: () => _confirmPublish(
                        context, getAnnouncementSubject(detail, languageCode)),
                  ),
                ),
        );
      },
    );
  }
}
