import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/location/picked_location.dart';

class SecurityNewIncidentState extends Equatable {
  const SecurityNewIncidentState({
    this.typeIndex = 0,
    this.photos = const [],
    this.notifyManagement = false,
  });

  final int typeIndex;
  final List<Uint8List> photos;
  final bool notifyManagement;

  SecurityNewIncidentState copyWith({
    int? typeIndex,
    List<Uint8List>? photos,
    bool? notifyManagement,
  }) =>
      SecurityNewIncidentState(
        typeIndex: typeIndex ?? this.typeIndex,
        photos: photos ?? this.photos,
        notifyManagement: notifyManagement ?? this.notifyManagement,
      );

  @override
  List<Object?> get props => [typeIndex, photos.length, notifyManagement];
}

class SecurityNewIncidentCubit extends Cubit<SecurityNewIncidentState> {
  SecurityNewIncidentCubit() : super(const SecurityNewIncidentState());

  static const int maxPhotos = 3;

  final TextEditingController placeController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();
  PickedLocation? location;

  void setLocation(PickedLocation picked) {
    location = picked;
    placeController.text = picked.label;
  }

  void selectType(int index) => emit(state.copyWith(typeIndex: index));

  void setNotifyManagement(bool value) =>
      emit(state.copyWith(notifyManagement: value));

  bool get canAddPhoto => state.photos.length < maxPhotos;

  void addPhoto(Uint8List bytes) {
    if (!canAddPhoto) return;
    emit(state.copyWith(photos: [...state.photos, bytes]));
  }

  void removePhoto(int index) {
    if (index < 0 || index >= state.photos.length) return;
    emit(state.copyWith(photos: [...state.photos]..removeAt(index)));
  }

  @override
  Future<void> close() {
    placeController.dispose();
    detailsController.dispose();
    return super.close();
  }
}
