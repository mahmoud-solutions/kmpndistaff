import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/desk_repository.dart';

class DeliverParcelParams extends Equatable {
  const DeliverParcelParams({
    required this.parcelId,
    required this.toProfileId,
  });

  final String parcelId;
  final int toProfileId;

  @override
  List<Object?> get props => [parcelId, toProfileId];
}

/// deliver_parcel for pickup parcels to an active unit member.
class DeliverParcel extends UseCase<void, DeliverParcelParams> {
  const DeliverParcel(this._repository);

  final DeskRepository _repository;

  @override
  ResultVoid call(DeliverParcelParams params) => _repository.deliverParcel(
      parcelId: params.parcelId, toProfileId: params.toProfileId);
}
