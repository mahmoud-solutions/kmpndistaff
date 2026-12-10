import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/planner_repository.dart';

class ClosePlannerOrderParams extends Equatable {
  const ClosePlannerOrderParams({
    required this.orderId,
    required this.reason,
    required this.version,
  });

  final String orderId;
  final String reason;
  final int version;

  @override
  List<Object?> get props => [orderId, reason, version];
}

/// plan_close: closes a not-solved order with a reason for the resident.
class ClosePlannerOrder extends UseCase<void, ClosePlannerOrderParams> {
  const ClosePlannerOrder(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(ClosePlannerOrderParams params) => _repository.closeOrder(
      orderId: params.orderId, reason: params.reason, version: params.version);
}
