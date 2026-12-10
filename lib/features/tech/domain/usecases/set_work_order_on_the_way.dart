import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

class SetWorkOrderOnTheWayParams extends Equatable {
  const SetWorkOrderOnTheWayParams({
    required this.id,
    required this.version,
  });

  final String id;
  final int version;

  @override
  List<Object?> get props => [id, version];
}

/// wo_on_the_way.
class SetWorkOrderOnTheWay extends UseCase<void, SetWorkOrderOnTheWayParams> {
  const SetWorkOrderOnTheWay(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(SetWorkOrderOnTheWayParams params) =>
      _repository.setOnTheWay(id: params.id, version: params.version);
}
