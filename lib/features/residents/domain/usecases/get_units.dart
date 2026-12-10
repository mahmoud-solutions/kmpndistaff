import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/residents_backend_entities.dart';
import '../repositories/residents_repository.dart';

class GetUnitsParams extends Equatable {
  const GetUnitsParams({
    required this.compoundId,
    this.filter,
  });

  final int compoundId;
  final String? filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// units_list: occupied, rented, vacant, suspended or all.
class GetUnits extends UseCase<List<UnitRowEntity>, GetUnitsParams> {
  const GetUnits(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<UnitRowEntity>> call(GetUnitsParams params) => _repository
      .getUnits(compoundId: params.compoundId, filter: params.filter);
}
