import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds which item of a row of choices (filter chips, tabs…) is selected,
/// by its index. Screens provide one with BlocProvider instead of keeping
/// the index in a StatefulWidget.
class SelectionCubit extends Cubit<int> {
  SelectionCubit([super.initialIndex = 0]);

  void select(int index) {
    if (index != state) emit(index);
  }
}
