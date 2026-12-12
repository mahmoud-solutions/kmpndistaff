import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/media/voice_note.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_voice_note.dart';
import '../../../auth/presentation/cubit/staff_session_cubit.dart';
import '../cubit/my_shift_cubit.dart';
import '../cubit/my_shift_state.dart';
import '../helpers/shift_time_formatting.dart';
import '../widgets/shift_end/shift_end_actions_widget.dart';
import '../widgets/shift_end/shift_end_body.dart';
import '../widgets/shift_status/shift_status_body.dart';

/// `/shift-end/:role` with a backend: the shift's times, an optional note
/// and voice note for the next person, and «سلّم الوردية» which uploads the
/// voice note and calls `end_shift`. The shift is handed over only after
/// its scheduled end time; until then the button is off.
///
/// The counts of the summary (entries, refusals…) are stored by the server
/// when the shift ends and are not readable before, so they are not shown.
class StaffShiftEndScreen extends StatefulWidget {
  const StaffShiftEndScreen({super.key, required this.role});

  final StaffRole role;

  @override
  State<StaffShiftEndScreen> createState() => _StaffShiftEndScreenState();
}

class _StaffShiftEndScreenState extends State<StaffShiftEndScreen> {
  final MyShiftCubit _myShift = serviceLocator<MyShiftCubit>();
  final TextEditingController _noteController = TextEditingController();
  VoiceNote? _voiceNote;

  /// Rebuilds now and then so the button turns on when the shift ends.
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    if (_myShift.state.shift == null) _myShift.loadMyCurrentShift();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyShiftCubit, MyShiftState>(
      bloc: _myShift,
      builder: (context, state) {
        final shift = state.shift;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.shiftEndTitle.tr()),
          body: shift == null
              ? const ShiftStatusBody.loading()
              : ShiftEndBody(
                  startTime: clockOf(shift.startsAt),
                  endTime: clockOf(shift.endsAt),
                  facts: const [],
                  items: const [],
                  noteController: _noteController,
                  voiceNote: AppVoiceNoteRecorder(
                    isEnabled: !state.isSubmitting,
                    onChanged: (note) => _voiceNote = note,
                  ),
                ),
          pinned: shift == null
              ? null
              : ShiftEndActionsWidget(
                  isLoading: state.isSubmitting,
                  explanation: _isOver(shift.endsAt)
                      ? null
                      : LocaleKeys.shiftEndNotYet.tr(
                          namedArgs: {'time': clockOf(shift.endsAt)}),
                  onHandOverPressed: _isOver(shift.endsAt)
                      ? () => _handOver(context)
                      : null,
                ),
        );
      },
    );
  }

  static bool _isOver(DateTime endsAt) => !DateTime.now().isBefore(endsAt);

  Future<void> _handOver(BuildContext context) async {
    final failure = await _myShift.endMyShift(
      _noteController.text,
      voiceNote: _voiceNote,
    );
    if (!context.mounted) return;
    if (failure != null) {
      final shift = _myShift.state.shift;
      if (failure.code == 'shift_not_over' && shift != null) {
        context.showAppMessage(LocaleKeys.shiftEndNotYet
            .tr(namedArgs: {'time': clockOf(shift.endsAt)}));
        return;
      }
      context.showFailureMessage(failure);
      return;
    }
    context.showAppMessage(LocaleKeys.shiftHandedOverMessage.tr());
    // With several roles the next one is picked; with one, the start
    // screen shows the next shift when it is due.
    final roles = serviceLocator<StaffSessionCubit>().state.roles;
    context.go(
      roles.length > 1
          ? AppRoutes.rolePicker
          : AppRoutes.shiftStartFor(widget.role),
    );
  }
}
