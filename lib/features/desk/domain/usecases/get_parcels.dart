import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/desk_backend_entities.dart';
import '../repositories/desk_repository.dart';

class GetParcelsParams extends Equatable {
  const GetParcelsParams({
    required this.compoundId,
    required this.status,
  });

  final int compoundId;
  final DeskParcelStatus status;

  @override
  List<Object?> get props => [compoundId, status];
}

/// parcels_list of one status, oldest first.
class GetParcels extends UseCase<List<DeskParcelRowEntity>, GetParcelsParams> {
  const GetParcels(this._repository);

  final DeskRepository _repository;

  @override
  ResultFuture<List<DeskParcelRowEntity>> call(GetParcelsParams params) =>
      _repository.getParcels(
          compoundId: params.compoundId, status: params.status);
}
