import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/location/picked_location.dart';

class TechFaultState extends Equatable {
  const TechFaultState({
    this.typeIndex = 0,
    this.isUrgent = false,
    this.photo,
    this.location,
  });

  final int typeIndex;
  final bool isUrgent;
  final Uint8List? photo;
  final PickedLocation? location;

  @override
  List<Object?> get props => [typeIndex, isUrgent, photo, location];
}

class TechFaultCubit extends Cubit<TechFaultState> {
  TechFaultCubit() : super(const TechFaultState());

  final TextEditingController placeController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  void selectType(int index) => emit(TechFaultState(
        typeIndex: index,
        isUrgent: state.isUrgent,
        photo: state.photo,
        location: state.location,
      ));

  void setUrgent(bool isUrgent) => emit(TechFaultState(
        typeIndex: state.typeIndex,
        isUrgent: isUrgent,
        photo: state.photo,
        location: state.location,
      ));

  void setPhoto(Uint8List photo) => emit(TechFaultState(
        typeIndex: state.typeIndex,
        isUrgent: state.isUrgent,
        photo: photo,
        location: state.location,
      ));

  void setLocation(PickedLocation location) {
    placeController.text = location.label;
    emit(TechFaultState(
      typeIndex: state.typeIndex,
      isUrgent: state.isUrgent,
      photo: state.photo,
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
