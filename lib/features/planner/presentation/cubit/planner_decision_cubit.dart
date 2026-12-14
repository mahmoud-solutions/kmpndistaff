import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PlannerDecisionState extends Equatable {
  const PlannerDecisionState({this.optionIndex = 0, this.dayIndex = 1});

  final int optionIndex;
  final int dayIndex;

  @override
  List<Object?> get props => [optionIndex, dayIndex];
}

class PlannerDecisionCubit extends Cubit<PlannerDecisionState> {
  PlannerDecisionCubit() : super(const PlannerDecisionState());

  static const List<int> contractorDays = [1, 2, 3, 7];

  final TextEditingController noteController = TextEditingController();
  final TextEditingController reasonController = TextEditingController();

  DateTime get contractorDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day)
        .add(Duration(days: contractorDays[state.dayIndex]));
  }

  void selectOption(int index) =>
      emit(PlannerDecisionState(optionIndex: index, dayIndex: state.dayIndex));

  void selectDay(int index) =>
      emit(PlannerDecisionState(optionIndex: state.optionIndex, dayIndex: index));

  @override
  Future<void> close() {
    noteController.dispose();
    reasonController.dispose();
    return super.close();
  }
}
