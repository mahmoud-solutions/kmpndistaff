import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TechPartSheetCubit extends Cubit<int> {
  TechPartSheetCubit() : super(0);

  final TextEditingController partController = TextEditingController();

  void selectBringer(int index) => emit(index);

  @override
  Future<void> close() {
    partController.dispose();
    return super.close();
  }
}
