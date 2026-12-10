import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_resident_match_entity.dart';
import '../repositories/gate_repository.dart';

class SearchResidentsParams extends Equatable {
  const SearchResidentsParams({
    required this.compoundId,
    required this.query,
  });

  final int compoundId;
  final String query;

  @override
  List<Object?> get props => [compoundId, query];
}

/// search_residents by name or unit.
class SearchResidents
    extends UseCase<List<GateResidentMatchEntity>, SearchResidentsParams> {
  const SearchResidents(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GateResidentMatchEntity>> call(
          SearchResidentsParams params) =>
      _repository.searchResidents(
          compoundId: params.compoundId, query: params.query);
}
