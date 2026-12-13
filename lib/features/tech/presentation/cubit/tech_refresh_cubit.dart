import 'package:flutter_bloc/flutter_bloc.dart';

class TechRefreshCubit extends Cubit<int> {
  TechRefreshCubit() : super(0);

  void tasksChanged() => emit(state + 1);
}
