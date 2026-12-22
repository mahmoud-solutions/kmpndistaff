import '../../../../domain/entities/residents_backend_entities.dart';

sealed class ResidentsSearchState {
  const ResidentsSearchState({this.rows = const [], this.filterIndex = 0});

  final List<ResidentSearchRowEntity> rows;
  final int filterIndex;
}

final class ResidentsSearchInitialState extends ResidentsSearchState {
  const ResidentsSearchInitialState();
}

final class ResidentsSearchLoadingState extends ResidentsSearchState {
  const ResidentsSearchLoadingState({super.filterIndex});
}

final class ResidentsSearchSuccessState extends ResidentsSearchState {
  const ResidentsSearchSuccessState({
    required super.rows,
    required super.filterIndex,
  });
}

final class ResidentsSearchEmptyState extends ResidentsSearchState {
  const ResidentsSearchEmptyState({super.filterIndex});
}

final class ResidentsSearchNeedsMoreLettersState extends ResidentsSearchState {
  const ResidentsSearchNeedsMoreLettersState({super.filterIndex});
}

final class ResidentsSearchFailureState extends ResidentsSearchState {
  const ResidentsSearchFailureState({required this.message, super.filterIndex});

  final String message;
}
