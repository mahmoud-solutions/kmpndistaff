import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/planner_repository.dart';

class CreatePlannedTaskParams extends Equatable {
  const CreatePlannedTaskParams({
    required this.compoundId,
    required this.trade,
    required this.place,
    required this.description,
    required this.urgent,
    this.latitude,
    this.longitude,
  });

  final int compoundId;
  final String trade;
  final String place;
  final String description;
  final bool urgent;
  final double? latitude;
  final double? longitude;

  @override
  List<Object?> get props =>
      [compoundId, trade, place, description, urgent, latitude, longitude];
}

/// create_planned_task.
class CreatePlannedTask extends UseCase<void, CreatePlannedTaskParams> {
  const CreatePlannedTask(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(CreatePlannedTaskParams params) =>
      _repository.createPlannedTask(
          compoundId: params.compoundId,
          trade: params.trade,
          place: params.place,
          description: params.description,
          urgent: params.urgent,
          latitude: params.latitude,
          longitude: params.longitude);
}
