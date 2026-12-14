import 'package:flutter_bloc/flutter_bloc.dart';

class TechDeliveryCubit extends Cubit<bool> {
  TechDeliveryCubit({required bool isPickedUp}) : super(isPickedUp);

  void pickedUp() => emit(true);
}
