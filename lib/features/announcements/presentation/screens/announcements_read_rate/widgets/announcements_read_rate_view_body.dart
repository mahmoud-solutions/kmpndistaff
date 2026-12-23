import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_section_header.dart';
import '../../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../../core/widgets/app_status_body.dart';
import '../../../../helpers/announcements_helpers.dart';
import '../../../announcements_routes.dart';
import '../../../manger/cubits/announcements_read_rate_cubit/announcements_read_rate_cubit.dart';
import '../../../manger/cubits/announcements_read_rate_cubit/announcements_read_rate_state.dart';
import 'announcements_read_rate_row_widget.dart';
import 'announcements_read_rate_summary_widget.dart';

class AnnouncementsReadRateViewBody extends StatelessWidget {
  const AnnouncementsReadRateViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AnnouncementsReadRateCubit>();
    return BlocBuilder<AnnouncementsReadRateCubit, AnnouncementsReadRateState>(
      builder: (context, state) => switch (state) {
        AnnouncementsReadRateInitialState() ||
        AnnouncementsReadRateLoadingState() =>
          const AppStatusBody.loading(),
        AnnouncementsReadRateEmptyState() => AppStatusBody.message(
            icon: AppIcons.megaphone,
            title: LocaleKeys.announcementsReadRateEmpty.tr(),
            line: LocaleKeys.announcementsReadRateLine.tr(),
          ),
        AnnouncementsReadRateFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.announcementsReadRateTitle.tr(),
            line: message,
          ),
        AnnouncementsReadRateSuccessState(:final rows) => Padding(
            padding: AppSpace.screenHorizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnnouncementsReadRateSummaryWidget(
                  reads: getTotalReads(rows),
                  recipients: getTotalRecipients(rows),
                ),
                AppSectionHeader(
                    title: LocaleKeys.announcementsReadRateByAnnouncement.tr()),
                AppSpacedColumn(
                  children: [
                    for (final row in rows)
                      AnnouncementsReadRateRowWidget(
                        row: row,
                        onPressed: () async {
                          await context
                              .push(AnnouncementsRoutes.homeDetail(row.id));
                          await cubit.getPublishedAnnouncements();
                        },
                      ),
                  ],
                ),
                Gap.h24,
              ],
            ),
          ),
      },
    );
  }
}
