import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/tech_work_order_entity.dart';
import '../../domain/usecases/finish_cleaning_round.dart';
import '../../domain/usecases/get_tech_task.dart';
import '../../domain/usecases/set_cleaning_item.dart';
import '../cubit/tech_refresh_cubit.dart';
import '../tech_routes.dart';
import '../widgets/tech_cleaning/tech_cleaning_body.dart';

class StaffTechCleaningScreen extends StatelessWidget {
  const StaffTechCleaningScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techCleaningTitle.tr());
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(taskId),
      backRow: backRow,
      builder: (context, order, reload) {
        final items = order.cleaningItems;
        final doneCount = items.where((item) => item.isDone).length;
        final dueTime =
            order.dueAt == null ? '' : formatClock(clockOf(order.dueAt!));
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: TechCleaningBody(
              placeName: order.place ??
                  order.title ??
                  LocaleKeys.techCleaningTitle.tr(),
              progressLine: LocaleKeys.techCleaningProgress.tr(
                namedArgs: {
                  'done': ltrIsolate('$doneCount'),
                  'total': ltrIsolate('${items.length}'),
                  'time': dueTime,
                },
              ),
              items: items,
              onItemDone: (index) => send(
                () => serviceLocator<SetCleaningItem>()(
                  SetCleaningItemParams(
                    workOrderId: order.id,
                    itemIndex: items[index].index ?? index,
                    state: 'done',
                  ),
                ),
                onSuccess: (_) => reload(),
              ),
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.techCleaningHint.tr(),
              primary: AppPrimaryButton(
                label: LocaleKeys.techCleaningFinish.tr(),
                icon: AppIcons.checkCheck,
                isLoading: isBusy,
                onPressed: () => send(
                  () => serviceLocator<FinishCleaningRound>()(
                    FinishCleaningRoundParams(
                      id: order.id,
                      version: order.version,
                    ),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.techBackendCleaningFinished.tr());
                    serviceLocator<TechRefreshCubit>().tasksChanged();
                    context.go(TechRoutes.tasks);
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
