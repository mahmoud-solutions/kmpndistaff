import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/my_shift_entity.dart';
import '../../domain/entities/shift_handover_entity.dart';
import '../../../auth/presentation/navigation/staff_entry_navigation.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../cubit/my_shift_cubit.dart';
import '../cubit/my_shift_state.dart';
import '../helpers/shift_screen_texts.dart';
import '../helpers/shift_time_formatting.dart';
import '../widgets/shift_start/shift_start_actions_widget.dart';
import '../widgets/shift_start/shift_start_body.dart';
import '../widgets/shift_status/shift_status_body.dart';

/// `/shift-start/:role` with a backend: today's shift from the schedule
/// (`my_current_shift`), the previous person's note, one button that calls
/// `start_shift`. A shift that is already running opens the role's home.
class StaffShiftStartScreen extends StatefulWidget {
  const StaffShiftStartScreen({super.key, required this.role});

  final StaffRole role;

  @override
  State<StaffShiftStartScreen> createState() => _StaffShiftStartScreenState();
}

class _StaffShiftStartScreenState extends State<StaffShiftStartScreen> {
  final MyShiftCubit _myShift = serviceLocator<MyShiftCubit>();

  @override
  void initState() {
    super.initState();
    _myShift.loadMyCurrentShift();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MyShiftCubit, MyShiftState>(
      bloc: _myShift,
      // Opens the home once the shift is known to run: right after
      // starting it, or when it was started earlier.
      listenWhen: (previous, current) =>
          _isRunningAndLoaded(current) && !_isRunningAndLoaded(previous),
      listener: (context, state) => context.go(widget.role.homeLocation),
      builder: (context, state) {
        final shift = state.shift;
        if (state.status == MyShiftStatus.ready &&
            shift != null &&
            !shift.isStarted) {
          return _buildShiftToStart(context, shift, state.isSubmitting);
        }
        return AppScaffold(
          body: _buildStatus(state),
          pinned: state.isLoading || _isRunningAndLoaded(state)
              ? null
              : AppPinnedActions(
                  // Without a shift there is nothing to do here, so the
                  // staff member can leave (or try again later).
                  secondary: AppSecondaryButton(
                    label: LocaleKeys.commonSignOut.tr(),
                    icon: AppIcons.logOut,
                    onPressed: () =>
                        StaffEntryNavigation.signOutAndLeave(context),
                  ),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.shiftReload.tr(),
                    icon: AppIcons.rotateCw,
                    onPressed: _myShift.loadMyCurrentShift,
                  ),
                ),
        );
      },
    );
  }

  static bool _isRunningAndLoaded(MyShiftState state) =>
      state.status == MyShiftStatus.ready && (state.shift?.isRunning ?? false);

  Widget _buildStatus(MyShiftState state) {
    // A running shift opens the home (see the listener). If reading it
    // failed, the failure is shown below with «إعادة المحاولة».
    if (state.isLoading || _isRunningAndLoaded(state)) {
      return const ShiftStatusBody.loading();
    }
    return switch (state.status) {
      MyShiftStatus.nothingScheduled => ShiftStatusBody.message(
          icon: AppIcons.calendarX,
          title: LocaleKeys.shiftNoShiftTitle.tr(),
          line: LocaleKeys.shiftNoShiftLine.tr(),
        ),
      MyShiftStatus.failure => ShiftStatusBody.message(
          icon: AppIcons.wifiOff,
          title: LocaleKeys.shiftLoadFailedTitle.tr(),
          line: (state.loadFailure ?? const UnknownFailure())
              .toLocalizedMessage(),
        ),
      // Ready but already handed over.
      _ => ShiftStatusBody.message(
          icon: AppIcons.circleCheck,
          title: LocaleKeys.shiftHandedOverTitle.tr(),
          line: LocaleKeys.shiftHandedOverLine.tr(),
        ),
    };
  }

  Widget _buildShiftToStart(
    BuildContext context,
    MyShiftEntity shift,
    bool isStarting,
  ) {
    final handover = _handoverToShow(shift);
    return AppScaffold(
      body: ShiftStartBody(
        greeting: _greeting(context.locale.languageCode),
        date: dayAndDateOf(shift.startsAt, context.locale.languageCode),
        startTime: clockOf(shift.startsAt),
        endTime: clockOf(shift.endsAt),
        postName: shift.postName ?? widget.role.postKey.tr(),
        roleName: widget.role.titleKey.tr(),
        handover: handover,
      ),
      pinned: ShiftStartActionsWidget(
        fromName: shift.previousHandover?.fromName,
        isLoading: isStarting,
        onStartPressed: () => _startShift(context, shift),
      ),
    );
  }

  /// «صباح الخير، محمود» when the name is known, else «صباح الخير».
  String _greeting(String languageCode) {
    final name = StaffCompound.nameOr('', languageCode: languageCode).trim();
    if (name.isEmpty) return LocaleKeys.shiftGreeting.tr();
    return LocaleKeys.commonGoodMorning
        .tr(namedArgs: {'name': name.split(' ').first});
  }

  ShiftHandoverEntity? _handoverToShow(MyShiftEntity shift) {
    final previous = shift.previousHandover;
    if (previous == null) return null;
    final fromName = previous.fromName ?? LocaleKeys.shiftPreviousShift.tr();
    final handedOverAt = previous.handedOverAt;
    return ShiftHandoverEntity(
      fromLetter: firstLetter(fromName),
      fromName: fromName,
      shiftName: shiftPeriodName(previous.period),
      handedOverAt: handedOverAt == null ? '--:--' : clockOf(handedOverAt),
      note: previous.hasNote
          ? previous.note!
          : previous.hasVoiceNote
              ? ''
              : LocaleKeys.shiftNoNote.tr(),
      audioPath: previous.hasVoiceNote ? previous.audioPath : null,
      audioSeconds: previous.audioSeconds,
    );
  }

  Future<void> _startShift(BuildContext context, MyShiftEntity shift) async {
    final failure = await _myShift.startMyShift();
    if (failure == null || !context.mounted) return;
    if (failure.code == 'too_early') {
      context.showAppMessage(LocaleKeys.shiftTooEarly.tr(
          namedArgs: {'time': formatClock(clockOf(shift.earliestStartAt))}));
      return;
    }
    context.showFailureMessage(failure);
  }
}
