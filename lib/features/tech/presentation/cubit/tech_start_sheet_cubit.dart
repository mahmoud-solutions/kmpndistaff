import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TechStartSheetState extends Equatable {
  const TechStartSheetState({this.accessIndex = 0, this.photo});

  final int accessIndex;
  final Uint8List? photo;

  @override
  List<Object?> get props => [accessIndex, photo];
}

class TechStartSheetCubit extends Cubit<TechStartSheetState> {
  TechStartSheetCubit() : super(const TechStartSheetState());

  void selectAccess(int index) =>
      emit(TechStartSheetState(accessIndex: index, photo: state.photo));

  void setPhoto(Uint8List photo) =>
      emit(TechStartSheetState(accessIndex: state.accessIndex, photo: photo));
}
