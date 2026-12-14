import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/tech_work_order_entity.dart';
import '../../domain/usecases/finish_work_order.dart';
import '../../domain/usecases/get_tech_task.dart';
import '../cubit/tech_note_form_cubit.dart';
import '../cubit/tech_refresh_cubit.dart';
import '../tech_routes.dart';
import '../widgets/tech_blocked/tech_blocked_body.dart';

class StaffTechBlockedScreen extends StatelessWidget {
  const StaffTechBlockedScreen({super.key, required this.taskId});

  final String taskId;

  static List<AppChoiceData> _reasons() => [
        AppChoiceData(
          icon: AppIcons.packageX,
          title: LocaleKeys.techBlockedPartMissing.tr(),
          line: LocaleKeys.techBlockedPartMissingLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.users,
          title: LocaleKeys.techBlockedOtherSkill.tr(),
          line: LocaleKeys.techBlockedOtherSkillLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.shieldAlert,
          title: LocaleKeys.techBlockedUnsafe.tr(),
          line: LocaleKeys.techBlockedUnsafeLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techBlockedTitle.tr());
    final reasons = _reasons();
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(taskId),
      backRow: backRow,
      builder: (context, order, reload) => BlocProvider(
        create: (_) => TechNoteFormCubit(),
        child: Builder(
          builder: (context) {
            final form = context.read<TechNoteFormCubit>();
            return AppBackendAction(
              builder: (context, isBusy, send) => AppScaffold(
                backRow: backRow,
                body: TechBlockedBody(
                  reasons: reasons,
                  initialPart: '',
                  onReasonChanged: form.select,
                  partController: form.partController,
                  noteController: form.noteController,
                ),
                pinned: AppPinnedActions(
                  explanation: LocaleKeys.techBlockedHint.tr(),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.techBlockedSend.tr(),
                    icon: AppIcons.send,
                    isLoading: isBusy,
                    onPressed: () {
                      final note = [
                        reasons[form.state].title,
                        form.partController.text.trim(),
                        form.noteController.text.trim(),
                      ].where((part) => part.isNotEmpty).join(' — ');
                      send(
                        () => serviceLocator<FinishWorkOrder>()(
                          FinishWorkOrderParams(
                            id: order.id,
                            solved: false,
                            note: note,
                            version: order.version,
                          ),
                        ),
                        onSuccess: (_) {
                          context.showAppMessage(
                              LocaleKeys.techBackendSentToPlanner.tr());
                          serviceLocator<TechRefreshCubit>().tasksChanged();
                          context.go(TechRoutes.tasks);
                        },
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
