import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/break_kind.dart';
import '../../domain/entities/break_type_entity.dart';
import '../../domain/entities/running_break_entity.dart';
import '../cubit/my_shift_cubit.dart';
import '../cubit/my_shift_state.dart';
import '../helpers/shift_screen_texts.dart';
import '../helpers/shift_time_formatting.dart';
import '../widgets/break_time/break_time_actions_widget.dart';
import '../widgets/break_time/break_time_body.dart';
import '../widgets/break_time/break_time_selection_scope_widget.dart';

/// `/break/:role` with a backend: pick prayer, food or rest and call
/// `start_break`; while a break runs the same screen ends it (`end_break`),
/// so every shift role can come back on duty from «المزيد».
class StaffBreakScreen extends StatelessWidget {
  const StaffBreakScreen({super.key, required this.role});

  final StaffRole role;

  static const List<BreakKind> _kinds = BreakKind.selectableOnBreakScreen;

  static IconData _iconOf(BreakKind kind) => switch (kind) {
        BreakKind.prayer => AppIcons.moonStar,
        BreakKind.food => AppIcons.utensils,
        BreakKind.rest || BreakKind.techPause => AppIcons.coffee,
      };

  /// [endsAt] is the server's end when the break runs, else now + length.
  static BreakTypeEntity _typeOf(BreakKind kind, {DateTime? endsAt}) =>
      BreakTypeEntity(
        icon: _iconOf(kind),
        title: breakKindTitle(kind),
        length: LocaleKeys.breakTimeMinutes
            .tr(namedArgs: {'count': '${kind.defaultMinutes}'}),
        startLabel: breakKindStartLabel(kind),
        endsAt: clockOf(
          endsAt ?? DateTime.now().add(Duration(minutes: kind.defaultMinutes)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final myShift = serviceLocator<MyShiftCubit>();
    return BlocBuilder<MyShiftCubit, MyShiftState>(
      bloc: myShift,
      builder: (context, state) {
        final runningBreak = state.runningBreak;
        if (runningBreak != null) {
          return _buildRunningBreak(context, myShift, state, runningBreak);
        }
        return _buildBreakChoice(context, myShift, state);
      },
    );
  }

  Widget _buildBreakChoice(
    BuildContext context,
    MyShiftCubit myShift,
    MyShiftState state,
  ) {
    final types = [for (final kind in _kinds) _typeOf(kind)];
    return BreakTimeSelectionScopeWidget(
      initialIndex: _kinds.indexOf(BreakKind.food),
      builder: (context, selectedIndex, onSelected) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.breakTimeTitle.tr()),
        body: BreakTimeBody(
          types: types,
          selectedIndex: selectedIndex,
          onSelected: state.isSubmitting ? null : onSelected,
        ),
        pinned: BreakTimeActionsWidget(
          type: types[selectedIndex],
          isLoading: state.isSubmitting,
          onStartPressed: () =>
              _startBreak(context, myShift, _kinds[selectedIndex]),
        ),
      ),
    );
  }

  Widget _buildRunningBreak(
    BuildContext context,
    MyShiftCubit myShift,
    MyShiftState state,
    RunningBreakEntity runningBreak,
  ) {
    final kind =
        _kinds.contains(runningBreak.kind) ? runningBreak.kind : BreakKind.rest;
    final type = _typeOf(kind, endsAt: runningBreak.endsAt);
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.breakTimeTitle.tr()),
      body: BreakTimeBody(
        types: [type],
        selectedIndex: 0,
        heading: LocaleKeys.breakTimeRunningHeading.tr(),
        line: LocaleKeys.breakTimeEndsHint
            .tr(namedArgs: {'time': formatClock(type.endsAt)}),
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
          label: LocaleKeys.breakTimeEnd.tr(),
          icon: AppIcons.play,
          isLoading: state.isSubmitting,
          onPressed: () => _endBreak(context, myShift),
        ),
      ),
    );
  }

  Future<void> _startBreak(
    BuildContext context,
    MyShiftCubit myShift,
    BreakKind kind,
  ) async {
    final failure = await myShift.startMyBreak(kind);
    if (!context.mounted) return;
    if (failure != null) {
      context.showFailureMessage(failure);
      return;
    }
    context.go(role.breakHomeLocation);
  }

  Future<void> _endBreak(BuildContext context, MyShiftCubit myShift) async {
    final failure = await myShift.endMyBreak();
    if (!context.mounted) return;
    if (failure != null) {
      context.showFailureMessage(failure);
      return;
    }
    context.go(role.homeLocation);
  }
}
