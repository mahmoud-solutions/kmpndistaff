import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TechNoAnswerState extends Equatable {
  const TechNoAnswerState({this.reasonIndex = 0, this.photo});

  final int reasonIndex;
  final Uint8List? photo;

  @override
  List<Object?> get props => [reasonIndex, photo];
}

class TechNoAnswerCubit extends Cubit<TechNoAnswerState> {
  TechNoAnswerCubit() : super(const TechNoAnswerState());

  void selectReason(int index) =>
      emit(TechNoAnswerState(reasonIndex: index, photo: state.photo));

  void setPhoto(Uint8List photo) =>
      emit(TechNoAnswerState(reasonIndex: state.reasonIndex, photo: photo));
}
