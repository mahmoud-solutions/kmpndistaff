import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/call_contact.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/network/storage_files.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_photo_viewer_screen.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/tech_work_order_entity.dart';
import '../../domain/usecases/get_tech_task.dart';
import '../../domain/usecases/set_work_order_on_the_way.dart';
import '../../domain/usecases/start_work_order.dart';
import '../backend/tech_backend_texts.dart';
import '../tech_routes.dart';
import '../widgets/tech_task/tech_task_body.dart';
import '../widgets/tech_task/tech_task_start_sheet_widget.dart';

/// One work order with a backend (`task_detail`). New: «أنا في الطريق»
/// (`wo_on_the_way`). On the way: «وصلت» opens how the technician got in,
/// then `wo_start`, or «الساكن غير موجود». Working: opens the work screen.
class StaffTechTaskScreen extends StatelessWidget {
  const StaffTechTaskScreen({super.key, required this.taskId});

  final String taskId;

  static const List<String> _entryMethods = [
    'resident_opened',
    'key_from_security',
  ];

  static List<AppInfoLineData> factsOf(TechWorkOrderEntity order) => [
        AppInfoLineData(
          icon: AppIcons.mapPin,
          label: LocaleKeys.techTaskPlace.tr(),
          value: [order.unitName, order.place].whereType<String>().join('، '),
        ),
        AppInfoLineData(
          icon: AppIcons.clock,
          label: LocaleKeys.techTaskTime.tr(),
          value: TechBackendTexts.time(order),
        ),
        if (order.allowsEntryWhenAway case final allows?)
          AppInfoLineData(
            icon: AppIcons.keyRound,
            label: LocaleKeys.techTaskAbsentResident.tr(),
            value: allows
                ? LocaleKeys.techBackendEntryWhenAwayAllowed.tr()
                : LocaleKeys.techBackendEntryWhenAwayNotAllowed.tr(),
          ),
      ];

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techTaskTitle.tr());
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(taskId),
      backRow: backRow,
      builder: (context, order, reload) {
        final residentName =
            order.residentName ?? LocaleKeys.techBackendResident.tr();
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: TechTaskBody(
              reference: order.reference ?? '',
              title: TechBackendTexts.title(order),
              description: order.description ?? '',
              facts: factsOf(order),
              residentLetter: firstLetter(residentName),
              residentName: residentName,
              onCallPressed: () =>
                  callContact(context, order.residentPhone),
              photosLabel: order.photoPaths.isEmpty
                  ? null
                  : TechBackendTexts.photosLabel(order.photoPaths.length),
              onPhotosPressed: () => openPhotoViewer(
                context,
                bucket: StorageFiles.maintenance,
                paths: order.photoPaths,
              ),
            ),
            pinned: AppPinnedActions(
              explanation: order.status.canStartGoing
                  ? LocaleKeys.techTaskHint
                      .tr(namedArgs: {'name': residentName})
                  : null,
              primary: switch (order.status) {
                WorkOrderStatus.newOrder ||
                WorkOrderStatus.reopened =>
                  AppPrimaryButton(
                    label: LocaleKeys.techTaskOnMyWay.tr(),
                    icon: AppIcons.navigation,
                    isLoading: isBusy,
                    onPressed: () => send(
                      () => serviceLocator<SetWorkOrderOnTheWay>()(
                        SetWorkOrderOnTheWayParams(
                            id: order.id, version: order.version),
                      ),
                      onSuccess: (_) {
                        context.showAppMessage(
                            LocaleKeys.techBackendOnTheWayDone.tr());
                        reload();
                      },
                    ),
                  ),
                WorkOrderStatus.onTheWay => AppPrimaryButton(
                    label: LocaleKeys.techTaskArrived.tr(),
                    icon: AppIcons.mapPin,
                    isLoading: isBusy,
                    onPressed: () {
                      var accessIndex = 0;
                      showAppFloatingSheet<void>(
                        context,
                        builder: (sheetContext) => TechTaskStartSheetWidget(
                          placeName: [order.unitName, order.place]
                              .whereType<String>()
                              .join('، '),
                          accessOptions: [
                            AppChoiceData(
                              icon: AppIcons.doorOpen,
                              title: LocaleKeys.techTaskResidentOpened.tr(),
                              line: LocaleKeys.techTaskResidentHere
                                  .tr(namedArgs: {'name': residentName}),
                            ),
                            AppChoiceData(
                              icon: AppIcons.keyRound,
                              title: LocaleKeys.techTaskKeyFromSecurity.tr(),
                              line: LocaleKeys.techTaskKeyLine.tr(),
                            ),
                          ],
                          onAccessChanged: (index) => accessIndex = index,
                          onStartPressed: () {
                            Navigator.pop(sheetContext);
                            send(
                              () => serviceLocator<StartWorkOrder>()(
                                StartWorkOrderParams(
                                  id: order.id,
                                  entryMethod: _entryMethods[accessIndex],
                                  version: order.version,
                                ),
                              ),
                              onSuccess: (_) {
                                context.showAppMessage(
                                    LocaleKeys.techBackendStarted.tr());
                                context.pushReplacement(
                                    TechRoutes.working(order.id));
                              },
                            );
                          },
                          onResidentAbsentPressed: () {
                            Navigator.pop(sheetContext);
                            context
                                .pushReplacement(TechRoutes.noAnswer(order.id));
                          },
                        ),
                      );
                    },
                  ),
                WorkOrderStatus.inProgress ||
                WorkOrderStatus.waitingForPart =>
                  AppPrimaryButton(
                    label: LocaleKeys.techTaskStartWork.tr(),
                    icon: AppIcons.play,
                    onPressed: () =>
                        context.pushReplacement(TechRoutes.working(order.id)),
                  ),
                WorkOrderStatus.done ||
                WorkOrderStatus.notSolved ||
                WorkOrderStatus.cancelled =>
                  AppPrimaryButton(
                    label: TechBackendTexts.status(order.status),
                    icon: AppIcons.check,
                  ),
              },
            ),
          ),
        );
      },
    );
  }
}
