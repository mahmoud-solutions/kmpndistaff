import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/planner_repository.dart';

class SetRecurringTaskActiveParams extends Equatable {
  const SetRecurringTaskActiveParams({
    required this.taskId,
    required this.active,
  });

  final String taskId;
  final bool active;

  @override
  List<Object?> get props => [taskId, active];
}

/// set_recurring_task_active: pauses or resumes it.
class SetRecurringTaskActive
    extends UseCase<void, SetRecurringTaskActiveParams> {
  const SetRecurringTaskActive(this._repository);

  final PlannerRepository _repository;

  @override
  ResultVoid call(SetRecurringTaskActiveParams params) => _repository
      .setRecurringTaskActive(taskId: params.taskId, active: params.active);
}
