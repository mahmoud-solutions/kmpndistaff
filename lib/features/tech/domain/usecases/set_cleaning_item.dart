import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

class SetCleaningItemParams extends Equatable {
  const SetCleaningItemParams({
    required this.workOrderId,
    required this.itemIndex,
    required this.state,
  });

  final String workOrderId;
  final int itemIndex;
  final String state;

  @override
  List<Object?> get props => [workOrderId, itemIndex, state];
}

/// set_cleaning_item: pending, done or postponed.
class SetCleaningItem extends UseCase<void, SetCleaningItemParams> {
  const SetCleaningItem(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(SetCleaningItemParams params) => _repository.setCleaningItem(
      workOrderId: params.workOrderId,
      itemIndex: params.itemIndex,
      state: params.state);
}
