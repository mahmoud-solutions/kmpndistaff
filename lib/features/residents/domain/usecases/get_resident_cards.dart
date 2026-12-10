import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/residents_backend_entities.dart';
import '../repositories/residents_repository.dart';

class GetResidentCardsParams extends Equatable {
  const GetResidentCardsParams({
    required this.compoundId,
    required this.filter,
  });

  final int compoundId;
  final String filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// cards_list: active, lost_reports or blocked.
class GetResidentCards
    extends UseCase<List<ResidentCardRowEntity>, GetResidentCardsParams> {
  const GetResidentCards(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<ResidentCardRowEntity>> call(
          GetResidentCardsParams params) =>
      _repository.getCards(
          compoundId: params.compoundId, filter: params.filter);
}
