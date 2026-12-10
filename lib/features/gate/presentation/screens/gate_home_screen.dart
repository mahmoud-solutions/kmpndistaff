import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_env.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/presentation/load_cubit.dart';
import '../../../../core/presentation/load_state.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/gate_alert_kind.dart';
import '../../domain/entities/gate_demo_event_entity.dart';
import '../../domain/entities/gate_home_mode.dart';
import '../../domain/entities/gate_resident_answer.dart';
import '../../domain/entities/gate_waiting_request_entity.dart';
import '../../domain/entities/gate_walkin_entities.dart';
import '../../../shift/presentation/cubit/my_shift_cubit.dart';
import '../../../shift/presentation/cubit/my_shift_state.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/usecases/cancel_walkin.dart';
import '../backend/gate_home_snapshot.dart';
import 'staff_gate_lockdown_alert_screen.dart';
import '../gate_routes.dart';
import '../widgets/gate_home/gate_home_body.dart';
import '../widgets/gate_home/gate_home_demo_panel_sheet_widget.dart';
import '../../../auth/presentation/staff_compound.dart';

class GateHomeScreen extends StatelessWidget {
  const GateHomeScreen({super.key, this.mode = GateHomeMode.normal});

  final GateHomeMode mode;

  List<GateWaitingRequestEntity> get _waitingRequests => [
        GateWaitingRequestEntity(
          letter: LocaleKeys.gateSampleWaitingLetter.tr(),
          visitorName: LocaleKeys.gateSampleWaitingVisitor.tr(),
          destination: LocaleKeys.gateSampleWaitingLine.tr(),
          secondsLeft: 78,
        ),
      ];

  List<GateDemoEventEntity> get _demoEvents => [
        GateDemoEventEntity(
            icon: AppIcons.userCheck,
            label: LocaleKeys.demoResidentApproved.tr()),
        GateDemoEventEntity(
            icon: AppIcons.userX, label: LocaleKeys.demoResidentRefused.tr()),
        GateDemoEventEntity(
            icon: AppIcons.heartPulse, label: LocaleKeys.demoMedicalCall.tr()),
        GateDemoEventEntity(
            icon: AppIcons.wrench,
            label: LocaleKeys.demoMaintenanceRequest.tr()),
        GateDemoEventEntity(
            icon: AppIcons.package, label: LocaleKeys.demoNewParcel.tr()),
        GateDemoEventEntity(
            icon: AppIcons.userPlus, label: LocaleKeys.demoNewResident.tr()),
        GateDemoEventEntity(
            icon: AppIcons.star, label: LocaleKeys.demoTaskRated.tr()),
        GateDemoEventEntity(
            icon: AppIcons.calendarPlus,
            label: LocaleKeys.demoPaidBooking.tr()),
        GateDemoEventEntity(
            icon: AppIcons.calendarX,
            label: LocaleKeys.demoBookingCancelled.tr()),
        GateDemoEventEntity(
            icon: AppIcons.idCard, label: LocaleKeys.demoLostCard.tr()),
        GateDemoEventEntity(
            icon: AppIcons.search, label: LocaleKeys.demoLostItem.tr()),
        GateDemoEventEntity(
            icon: AppIcons.rotateCcw, label: LocaleKeys.demoReset.tr()),
      ];

  String? _demoEventRoute(int index) => switch (index) {
        0 => GateRoutes.residentAnswer(GateResidentAnswer.approved),
        1 => GateRoutes.residentAnswer(GateResidentAnswer.refused),
        2 => GateRoutes.alert(GateAlertKind.ambulance),
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    if (!AppEnv.hasBackend) {
      return _buildHome(
        context,
        mode: mode,
        gateName: LocaleKeys.gateGateName.tr(),
        shiftEndTime: '14:00',
        breakEndTime: '12:30',
        coverName: LocaleKeys.gateSampleCoverName.tr(),
      );
    }
    // With a backend the break comes from the shift, not from the address.
    final myShift = serviceLocator<MyShiftCubit>();
    return BlocProvider(
      create: (_) => LoadCubit<GateHomeSnapshot>(
        loadGateHomeSnapshot,
        refreshEvery: const Duration(seconds: 8),
      )..load(),
      child: BlocConsumer<LoadCubit<GateHomeSnapshot>,
          LoadState<GateHomeSnapshot>>(
        listener: (context, snapshotState) {
          final emergencyId = snapshotState.data?.emergency?.emergencyId;
          if (emergencyId == null ||
              StaffGateLockdownAlertScreen.acknowledgedIds
                  .contains(emergencyId)) {
            return;
          }
          StaffGateLockdownAlertScreen.acknowledgedIds.add(emergencyId);
          context.push(GateRoutes.alert(GateAlertKind.lockdown));
        },
        builder: (context, snapshotState) =>
            BlocBuilder<MyShiftCubit, MyShiftState>(
          bloc: myShift,
          builder: (context, state) {
            final snapshot = snapshotState.data;
            final shift = state.shift;
            final runningBreak = state.runningBreak;
            final breakEndsAt = runningBreak?.endsAt;
            return _buildHome(
              context,
              mode: runningBreak != null
                  ? GateHomeMode.onBreak
                  : mode == GateHomeMode.offline
                      ? GateHomeMode.offline
                      : GateHomeMode.normal,
              gateName: shift?.postName ?? LocaleKeys.gateGateName.tr(),
              shiftEndTime: shift == null ? '--:--' : clockOf(shift.endsAt),
              breakEndTime:
                  breakEndsAt == null ? '--:--' : clockOf(breakEndsAt),
              coverName: null,
              onEndBreakPressed: () => _endBreak(context, myShift),
              insideCount: snapshot?.insideCounts.total ?? 0,
              expectedCount: snapshot?.expectedWithinHour ?? 0,
              hasUnreadNotifications:
                  (snapshot?.unreadNotificationsCount ?? 0) > 0,
              waitingRequests: [
                for (final walkin in snapshot?.waitingWalkins ??
                    const <GatePendingWalkinEntity>[])
                  GateWaitingRequestEntity(
                    requestId: walkin.requestId,
                    letter: firstLetter(walkin.visitorName),
                    visitorName: walkin.visitorName,
                    destination: walkin.unitName ?? '',
                    secondsLeft: walkin.secondsLeft,
                  ),
              ],
              onWaitingRequestCancelled: (request) =>
                  _cancelWalkin(context, request),
            );
          },
        ),
      ),
    );
  }

  Future<void> _cancelWalkin(
    BuildContext context,
    GateWaitingRequestEntity request,
  ) async {
    final requestId = request.requestId;
    if (requestId == null) return;
    final result = await serviceLocator<CancelWalkin>()(requestId);
    if (!context.mounted) return;
    result.match(
      context.showFailureMessage,
      (_) {
        context.showAppMessage(LocaleKeys.gateBackendRequestCancelled.tr());
        context.read<LoadCubit<GateHomeSnapshot>>().load(isSilent: true);
      },
    );
  }

  Future<void> _endBreak(BuildContext context, MyShiftCubit myShift) async {
    final failure = await myShift.endMyBreak();
    if (!context.mounted) return;
    if (failure != null) {
      context.showFailureMessage(failure);
      return;
    }
    context.go(GateRoutes.home);
  }

  Widget _buildHome(
    BuildContext context, {
    required GateHomeMode mode,
    required String gateName,
    required String shiftEndTime,
    required String breakEndTime,
    required String? coverName,
    VoidCallback? onEndBreakPressed,
    int insideCount = 42,
    int expectedCount = 9,
    bool hasUnreadNotifications = false,
    List<GateWaitingRequestEntity>? waitingRequests,
    ValueChanged<GateWaitingRequestEntity>? onWaitingRequestCancelled,
  }) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: GateHomeBody(
        mode: mode,
        staffName: StaffCompound.nameOr(
          LocaleKeys.rolesGateStaff.tr(),
          languageCode: context.locale.languageCode,
        ),
        gateName: gateName,
        shiftEndTime: shiftEndTime,
        insideCount: insideCount,
        expectedCount: expectedCount,
        hasUnreadNotifications: hasUnreadNotifications,
        waitingRequests: waitingRequests ?? _waitingRequests,
        onWaitingRequestCancelled: onWaitingRequestCancelled,
        breakEndTime: breakEndTime,
        coverName: coverName,
        pendingSyncCount: 3,
        onEndBreakPressed: onEndBreakPressed,
        onHeaderLongPressed: () => showAppFloatingSheet<void>(
          context,
          builder: (sheetContext) => GateHomeDemoPanelSheetWidget(
            events: _demoEvents,
            onEventSelected: (index) {
              Navigator.pop(sheetContext);
              final route = _demoEventRoute(index);
              if (route != null) context.push(route);
            },
          ),
        ),
      ),
    );
  }
}
