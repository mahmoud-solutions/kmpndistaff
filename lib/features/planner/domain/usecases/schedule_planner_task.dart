import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/planner_repository.dart';

class SchedulePlannerTaskParams extends Equatable {
  const SchedulePlannerTaskParams({
    required this.orderId,
    required this.date,
    required this.window,
    required this.version,
  });

  final String orderId;
  final DateTime date;
  final String window;
  final int version;

  @override
  List<Object?> get props => [orderId, date, window, version];
}

class SchedulePlannerTask extends UseCase<void, SchedulePlannerTaskParams> {
  const SchedulePlannerTask(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(SchedulePlannerTaskParams params) =>
      _repository.scheduleTask(
          orderId: params.orderId,
          date: params.date,
          window: params.window,
          version: params.version);
}
