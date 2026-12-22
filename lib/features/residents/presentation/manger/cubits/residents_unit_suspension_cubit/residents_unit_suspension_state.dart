import '../../../../domain/entities/unit_suspension_entity.dart';

sealed class ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionState({
    required this.startsOn,
    this.kindIndex = 0,
    this.endsOn,
    this.activeSuspension,
  });

  final int kindIndex;
  final DateTime startsOn;
  final DateTime? endsOn;
  final UnitSuspensionEntity? activeSuspension;
}

final class ResidentsUnitSuspensionInitialState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionInitialState({required super.startsOn});
}

final class ResidentsUnitSuspensionLoadingState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionLoadingState({required super.startsOn});
}

final class ResidentsUnitSuspensionSuccessState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionSuccessState({
    required super.startsOn,
    super.kindIndex,
    super.endsOn,
    super.activeSuspension,
  });
}

final class ResidentsUnitSuspensionFailureState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionFailureState(
      {required this.message, required super.startsOn});

  final String message;
}

final class ResidentsUnitSuspensionSaveLoadingState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionSaveLoadingState({
    required super.startsOn,
    super.kindIndex,
    super.endsOn,
    super.activeSuspension,
  });
}

final class ResidentsUnitSuspensionSaveSuccessState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionSaveSuccessState(
      {required this.isLifted, required super.startsOn});

  final bool isLifted;
}

final class ResidentsUnitSuspensionSaveFailureState
    extends ResidentsUnitSuspensionState {
  const ResidentsUnitSuspensionSaveFailureState({
    required this.message,
    required super.startsOn,
    super.kindIndex,
    super.endsOn,
    super.activeSuspension,
  });

  final String message;
}
