import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_status_body.dart';
import '../../../manger/cubits/announcements_detail_cubit/announcements_detail_cubit.dart';
import '../../../manger/cubits/announcements_detail_cubit/announcements_detail_state.dart';
import 'announcements_detail_content_widget.dart';

class AnnouncementsDetailViewBody extends StatelessWidget {
  const AnnouncementsDetailViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnnouncementsDetailCubit, AnnouncementsDetailState>(
      builder: (context, state) => switch (state) {
        AnnouncementsDetailFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.announcementsDetailTitle.tr(),
            line: message,
          ),
        _ => switch (state.detail) {
            null => const AppStatusBody.loading(),
            final detail => AnnouncementsDetailContentWidget(detail: detail),
          },
      },
    );
  }
}
