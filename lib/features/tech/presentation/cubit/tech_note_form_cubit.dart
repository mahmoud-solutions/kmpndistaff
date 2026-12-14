import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TechNoteFormCubit extends Cubit<int> {
  TechNoteFormCubit() : super(0);

  final TextEditingController noteController = TextEditingController();
  final TextEditingController partController = TextEditingController();

  void select(int index) => emit(index);

  @override
  Future<void> close() {
    noteController.dispose();
    partController.dispose();
    return super.close();
  }
}
