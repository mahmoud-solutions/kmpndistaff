import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/residents_backend_entities.dart';
import '../repositories/residents_repository.dart';

class SearchCompoundResidentsParams extends Equatable {
  const SearchCompoundResidentsParams({
    required this.compoundId,
    required this.query,
  });

  final int compoundId;
  final String query;

  @override
  List<Object?> get props => [compoundId, query];
}

/// search_residents for resident services.
class SearchCompoundResidents extends UseCase<List<ResidentSearchRowEntity>,
    SearchCompoundResidentsParams> {
  const SearchCompoundResidents(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<ResidentSearchRowEntity>> call(
          SearchCompoundResidentsParams params) =>
      _repository.searchResidents(
          compoundId: params.compoundId, query: params.query);
}
