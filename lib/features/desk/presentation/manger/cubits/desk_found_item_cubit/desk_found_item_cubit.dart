import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../../auth/presentation/staff_compound.dart';
import '../../../../domain/usecases/post_found_item_use_case.dart';
import '../../../../helpers/desk_found_item_helpers.dart';
import 'desk_found_item_state.dart';

class DeskFoundItemCubit extends Cubit<DeskFoundItemState> {
  DeskFoundItemCubit(this.postFoundItemUseCase)
      : super(const DeskFoundItemInitialState());

  final PostFoundItemUseCase postFoundItemUseCase;

  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController placeController = TextEditingController();
  final TextEditingController storagePlaceController = TextEditingController();

  void selectKind(String kindCode) => emit(DeskFoundItemInitialState(
      kindCode: kindCode, photoBytes: state.photoBytes));

  void putPhoto(Uint8List photoBytes) => emit(DeskFoundItemInitialState(
      kindCode: state.kindCode, photoBytes: photoBytes));

  void deletePhoto() =>
      emit(DeskFoundItemInitialState(kindCode: state.kindCode));

  Future<void> postFoundItem() async {
    final missingFieldMessage = getFoundItemMissingFieldMessage(
      kindCode: state.kindCode,
      description: descriptionController.text,
      foundAtPlace: placeController.text,
      storagePlace: storagePlaceController.text,
    );
    if (missingFieldMessage != null) {
      emit(DeskFoundItemFailureState(
          message: missingFieldMessage,
          kindCode: state.kindCode,
          photoBytes: state.photoBytes));
      return;
    }
    emit(DeskFoundItemLoadingState(
        kindCode: state.kindCode, photoBytes: state.photoBytes));
    final result = await StaffCompound.run(
      (compoundId) => postFoundItemUseCase(PostFoundItemParams(
        compoundId: compoundId,
        what: state.kindCode,
        description: descriptionController.text,
        foundAtPlace: placeController.text,
        storagePlace: storagePlaceController.text,
        photoBytes: state.photoBytes,
      )),
    );
    result.fold(
      (failure) => emit(DeskFoundItemFailureState(
          message: failure.toLocalizedMessage(),
          kindCode: state.kindCode,
          photoBytes: state.photoBytes)),
      (_) => emit(DeskFoundItemSuccessState(
          kindCode: state.kindCode, photoBytes: state.photoBytes)),
    );
  }

  @override
  Future<void> close() {
    descriptionController.dispose();
    placeController.dispose();
    storagePlaceController.dispose();
    return super.close();
  }
}
