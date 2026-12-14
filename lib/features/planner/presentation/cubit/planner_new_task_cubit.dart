import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/location/picked_location.dart';

class PlannerNewTaskState extends Equatable {
  const PlannerNewTaskState({
    this.tradeIndex = 0,
    this.isUrgent = false,
    this.location,
  });

  final int tradeIndex;
  final bool isUrgent;
  final PickedLocation? location;

  @override
  List<Object?> get props => [tradeIndex, isUrgent, location];
}

class PlannerNewTaskCubit extends Cubit<PlannerNewTaskState> {
  PlannerNewTaskCubit() : super(const PlannerNewTaskState());

  static const List<String> tradeCodes = [
    'plumbing',
    'electricity',
    'ac',
    'cleaning',
  ];

  final TextEditingController placeController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  String get tradeCode => tradeCodes[state.tradeIndex];

  bool get isFilled =>
      placeController.text.trim().isNotEmpty &&
      descriptionController.text.trim().isNotEmpty;

  void selectTrade(int index) => emit(PlannerNewTaskState(
        tradeIndex: index,
        isUrgent: state.isUrgent,
        location: state.location,
      ));

  void setUrgent(bool isUrgent) => emit(PlannerNewTaskState(
        tradeIndex: state.tradeIndex,
        isUrgent: isUrgent,
        location: state.location,
      ));

  void setLocation(PickedLocation location) {
    placeController.text = location.label;
    emit(PlannerNewTaskState(
      tradeIndex: state.tradeIndex,
      isUrgent: state.isUrgent,
      location: location,
    ));
  }

  @override
  Future<void> close() {
    placeController.dispose();
    descriptionController.dispose();
    return super.close();
  }
}
