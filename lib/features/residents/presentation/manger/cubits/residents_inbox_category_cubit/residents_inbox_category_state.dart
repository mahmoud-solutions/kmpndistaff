import '../../../../domain/entities/residents_backend_entities.dart';

sealed class ResidentsInboxCategoryState {
  const ResidentsInboxCategoryState({this.rows = const []});

  final List<ResidentsInboxRowEntity> rows;
}

final class ResidentsInboxCategoryInitialState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategoryInitialState();
}

final class ResidentsInboxCategoryLoadingState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategoryLoadingState();
}

final class ResidentsInboxCategorySuccessState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategorySuccessState({required super.rows});
}

final class ResidentsInboxCategoryEmptyState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategoryEmptyState();
}

final class ResidentsInboxCategoryFailureState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategoryFailureState({required this.message});

  final String message;
}

final class ResidentsInboxCategoryDecisionSuccessState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategoryDecisionSuccessState(
      {required this.isApproved, required super.rows});

  final bool isApproved;
}

final class ResidentsInboxCategoryDecisionFailureState
    extends ResidentsInboxCategoryState {
  const ResidentsInboxCategoryDecisionFailureState(
      {required this.message, required super.rows});

  final String message;
}
