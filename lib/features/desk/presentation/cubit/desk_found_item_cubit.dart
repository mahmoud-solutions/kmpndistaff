import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DeskFoundItemState extends Equatable {
  const DeskFoundItemState({this.kindIndex = 0, this.storageIndex = 0});

  final int kindIndex;
  final int storageIndex;

  @override
  List<Object?> get props => [kindIndex, storageIndex];
}

class DeskFoundItemCubit extends Cubit<DeskFoundItemState> {
  DeskFoundItemCubit() : super(const DeskFoundItemState());

  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController placeController = TextEditingController();

  void selectKind(int index) => emit(
      DeskFoundItemState(kindIndex: index, storageIndex: state.storageIndex));

  void selectStorage(int index) => emit(
      DeskFoundItemState(kindIndex: state.kindIndex, storageIndex: index));

  @override
  Future<void> close() {
    descriptionController.dispose();
    placeController.dispose();
    return super.close();
  }
}
