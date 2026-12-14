import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PlannerAppointment extends Equatable {
  const PlannerAppointment({required this.date, required this.window});

  final DateTime date;
  final String window;

  @override
  List<Object?> get props => [date, window];
}

class PlannerScheduleState extends Equatable {
  const PlannerScheduleState({this.dayIndex = 0, this.windowIndex = 0});

  final int dayIndex;
  final int windowIndex;

  @override
  List<Object?> get props => [dayIndex, windowIndex];
}

class PlannerScheduleCubit extends Cubit<PlannerScheduleState> {
  PlannerScheduleCubit({DateTime? initialDate, String? initialWindow})
      : days = _nextDays(),
        super(const PlannerScheduleState()) {
    final dayIndex = initialDate == null
        ? 0
        : days.indexWhere((day) =>
            day.year == initialDate.year &&
            day.month == initialDate.month &&
            day.day == initialDate.day);
    final windowIndex =
        initialWindow == null ? 0 : windows.indexOf(initialWindow);
    emit(PlannerScheduleState(
      dayIndex: dayIndex < 0 ? 0 : dayIndex,
      windowIndex: windowIndex < 0 ? 0 : windowIndex,
    ));
  }

  static const int dayCount = 7;
  static const List<String> windows = ['morning', 'afternoon', 'evening'];

  final List<DateTime> days;

  static List<DateTime> _nextDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [for (var i = 0; i < dayCount; i++) today.add(Duration(days: i))];
  }

  PlannerAppointment get appointment => PlannerAppointment(
        date: days[state.dayIndex],
        window: windows[state.windowIndex],
      );

  void selectDay(int index) =>
      emit(PlannerScheduleState(dayIndex: index, windowIndex: state.windowIndex));

  void selectWindow(int index) =>
      emit(PlannerScheduleState(dayIndex: state.dayIndex, windowIndex: index));
}
