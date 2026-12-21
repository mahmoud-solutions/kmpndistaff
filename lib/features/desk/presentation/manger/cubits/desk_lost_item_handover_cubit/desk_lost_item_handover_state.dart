import '../../../../domain/entities/desk_lost_report_entity.dart';

sealed class DeskLostItemHandoverState {
  const DeskLostItemHandoverState({
    this.reports = const [],
    this.isLikelyOnly = false,
  });

  final List<DeskLostReportEntity> reports;
  final bool isLikelyOnly;
}

final class DeskLostItemHandoverInitialState extends DeskLostItemHandoverState {
  const DeskLostItemHandoverInitialState();
}

final class DeskLostItemHandoverLoadingState extends DeskLostItemHandoverState {
  const DeskLostItemHandoverLoadingState();
}

final class DeskLostItemHandoverSuccessState extends DeskLostItemHandoverState {
  const DeskLostItemHandoverSuccessState({
    required super.reports,
    required super.isLikelyOnly,
  });
}

final class DeskLostItemHandoverEmptyState extends DeskLostItemHandoverState {
  const DeskLostItemHandoverEmptyState();
}

final class DeskLostItemHandoverFailureState extends DeskLostItemHandoverState {
  const DeskLostItemHandoverFailureState({required this.message});

  final String message;
}

final class DeskLostItemHandoverHandOverLoadingState
    extends DeskLostItemHandoverState {
  const DeskLostItemHandoverHandOverLoadingState({
    required super.reports,
    required super.isLikelyOnly,
  });
}

final class DeskLostItemHandoverHandOverSuccessState
    extends DeskLostItemHandoverState {
  const DeskLostItemHandoverHandOverSuccessState({required this.report});

  final DeskLostReportEntity report;
}

final class DeskLostItemHandoverHandOverFailureState
    extends DeskLostItemHandoverState {
  const DeskLostItemHandoverHandOverFailureState({
    required this.message,
    required super.reports,
    required super.isLikelyOnly,
  });

  final String message;
}
