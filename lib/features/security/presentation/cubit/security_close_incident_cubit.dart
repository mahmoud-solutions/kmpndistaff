import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SecurityCloseIncidentCubit extends Cubit<int> {
  SecurityCloseIncidentCubit() : super(0);

  final TextEditingController noteController = TextEditingController();

  void selectOutcome(int index) => emit(index);

  @override
  Future<void> close() {
    noteController.dispose();
    return super.close();
  }
}
