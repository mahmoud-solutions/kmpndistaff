import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/helpers/helper_functions.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../../core/widgets/app_status_body.dart';
import '../../../../domain/entities/residents_backend_entities.dart';
import '../../../../helpers/residents_helpers.dart';
import '../../../backend/residents_backend.dart';
import '../../../manger/cubits/residents_inbox_category_cubit/residents_inbox_category_cubit.dart';
import '../../../manger/cubits/residents_inbox_category_cubit/residents_inbox_category_state.dart';
import '../../../residents_routes.dart';

class ResidentsInboxCategoryViewBody extends StatelessWidget {
  const ResidentsInboxCategoryViewBody({super.key, required this.kind});

  final String kind;

  Future<void> _openRow(
      BuildContext context, ResidentsInboxRowEntity row) async {
    final cubit = context.read<ResidentsInboxCategoryCubit>();
    if (row.kind == 'household_member') {
      final item = ResidentsBackend.itemOf(row);
      final isApproved = await showAppConfirmSheet(
        context,
        icon: AppIcons.userPlus,
        title: item.title,
        message: item.line,
        confirmLabel: LocaleKeys.residentsTenantRequestApprove.tr(),
        confirmIcon: AppIcons.check,
        cancelLabel: LocaleKeys.residentsIdReviewReject.tr(),
      );
      await cubit.putHouseholdMemberDecision(
          invitationId: row.id, isApproved: isApproved);
      return;
    }
    final route = switch (row.kind) {
      'tenant_request' => ResidentsRoutes.tenantRequest(row.id),
      'listing' => ResidentsRoutes.ad(row.id),
      _ => ResidentsRoutes.registration(row.id),
    };
    await context.push(route);
    await cubit.getRows();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ResidentsInboxCategoryCubit,
        ResidentsInboxCategoryState>(
      builder: (context, state) => switch (state) {
        ResidentsInboxCategoryInitialState() ||
        ResidentsInboxCategoryLoadingState() =>
          const AppStatusBody.loading(),
        ResidentsInboxCategoryFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.wifiOff,
            title: LocaleKeys.residentsBackendInboxCategoryFailed.tr(),
            line: message,
          ),
        ResidentsInboxCategoryEmptyState() => AppStatusBody.message(
            icon: getInboxCategoryIcon(kind),
            title: LocaleKeys.residentsBackendInboxCategoryEmpty.tr(),
            line: LocaleKeys.residentsBackendInboxCategoryEmptyLine.tr(),
          ),
        _ => Padding(
            padding: AppSpace.screenHorizontal,
            child: AppSpacedColumn(
              children: [
                for (final row in state.rows)
                  () {
                    final item = ResidentsBackend.itemOf(row);
                    return AppListRowCard(
                      icon: item.icon,
                      title: item.title,
                      subtitle: item.line,
                      trailing: AppRowTimeTrailing(time: item.time),
                      onTap: () => _openRow(context, row),
                    );
                  }(),
              ],
            ),
          ),
      },
    );
  }
}
