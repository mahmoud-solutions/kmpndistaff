import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../domain/usecases/get_unit_active_suspension_use_case.dart';
import '../../../../domain/usecases/lift_unit_suspension.dart';
import '../../../../domain/usecases/suspend_unit.dart';
import '../../../../helpers/residents_helpers.dart';
import 'residents_unit_suspension_state.dart';

class ResidentsUnitSuspensionCubit extends Cubit<ResidentsUnitSuspensionState> {
  ResidentsUnitSuspensionCubit(
    this.getUnitActiveSuspensionUseCase,
    this.postUnitSuspensionUseCase,
    this.deleteUnitSuspensionUseCase, {
    required this.unitId,
    required DateTime today,
  }) : super(ResidentsUnitSuspensionInitialState(startsOn: today)) {
    fromController.text = getDateText(today);
  }

  final GetUnitActiveSuspensionUseCase getUnitActiveSuspensionUseCase;
  final SuspendUnit postUnitSuspensionUseCase;
  final LiftUnitSuspension deleteUnitSuspensionUseCase;
  final int unitId;

  final TextEditingController fromController = TextEditingController();
  final TextEditingController toController = TextEditingController();

  Future<void> getActiveSuspension() async {
    final startsOn = state.startsOn;
    emit(ResidentsUnitSuspensionLoadingState(startsOn: startsOn));
    final result = await getUnitActiveSuspensionUseCase(unitId);
    result.fold(
      (failure) => emit(ResidentsUnitSuspensionFailureState(
          message: failure.toLocalizedMessage(), startsOn: startsOn)),
      (suspension) => emit(ResidentsUnitSuspensionSuccessState(
        startsOn: startsOn,
        kindIndex: getUnitSuspensionKindIndex(suspension?.kind),
        activeSuspension: suspension,
      )),
    );
  }

  void selectKind(int kindIndex) => emit(ResidentsUnitSuspensionSuccessState(
        startsOn: state.startsOn,
        kindIndex: kindIndex,
        endsOn: state.endsOn,
        activeSuspension: state.activeSuspension,
      ));

  void putStartsOn(DateTime startsOn) {
    fromController.text = getDateText(startsOn);
    toController.clear();
    emit(ResidentsUnitSuspensionSuccessState(
      startsOn: startsOn,
      kindIndex: state.kindIndex,
      activeSuspension: state.activeSuspension,
    ));
  }

  void putEndsOn(DateTime? endsOn) {
    toController.text = getDateText(endsOn);
    emit(ResidentsUnitSuspensionSuccessState(
      startsOn: state.startsOn,
      kindIndex: state.kindIndex,
      endsOn: endsOn,
      activeSuspension: state.activeSuspension,
    ));
  }

  Future<void> postUnitSuspension() async {
    final current = state;
    emit(ResidentsUnitSuspensionSaveLoadingState(
      startsOn: current.startsOn,
      kindIndex: current.kindIndex,
      endsOn: current.endsOn,
      activeSuspension: current.activeSuspension,
    ));
    final endsOn = current.endsOn;
    final result = await postUnitSuspensionUseCase(SuspendUnitParams(
      unitId: unitId,
      kind: unitSuspensionKinds[current.kindIndex],
      startsOn: getDateValue(current.startsOn),
      endsOn: endsOn == null ? null : getDateValue(endsOn),
    ));
    result.fold(
      (failure) => emit(ResidentsUnitSuspensionSaveFailureState(
        message: failure.toLocalizedMessage(),
        startsOn: current.startsOn,
        kindIndex: current.kindIndex,
        endsOn: current.endsOn,
        activeSuspension: current.activeSuspension,
      )),
      (_) => emit(ResidentsUnitSuspensionSaveSuccessState(
          isLifted: false, startsOn: current.startsOn)),
    );
  }

  Future<void> deleteUnitSuspension(String suspensionId) async {
    final current = state;
    emit(ResidentsUnitSuspensionSaveLoadingState(
      startsOn: current.startsOn,
      kindIndex: current.kindIndex,
      endsOn: current.endsOn,
      activeSuspension: current.activeSuspension,
    ));
    final result = await deleteUnitSuspensionUseCase(suspensionId);
    result.fold(
      (failure) => emit(ResidentsUnitSuspensionSaveFailureState(
        message: failure.toLocalizedMessage(),
        startsOn: current.startsOn,
        kindIndex: current.kindIndex,
        endsOn: current.endsOn,
        activeSuspension: current.activeSuspension,
      )),
      (_) => emit(ResidentsUnitSuspensionSaveSuccessState(
          isLifted: true, startsOn: current.startsOn)),
    );
  }

  @override
  Future<void> close() {
    fromController.dispose();
    toController.dispose();
    return super.close();
  }
}
