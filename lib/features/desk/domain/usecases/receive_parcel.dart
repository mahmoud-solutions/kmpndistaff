import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/desk_repository.dart';

class ReceiveParcelParams extends Equatable {
  const ReceiveParcelParams({
    required this.unitId,
    this.residentProfileId,
    required this.carrier,
    required this.deliveryWay,
  });

  final int unitId;
  final int? residentProfileId;
  final String carrier;
  final String deliveryWay;

  @override
  List<Object?> get props => [unitId, residentProfileId, carrier, deliveryWay];
}

/// receive_parcel: staff, pickup or courier.
class ReceiveParcel extends UseCase<void, ReceiveParcelParams> {
  const ReceiveParcel(this._repository);

  final DeskRepository _repository;

  @override
  ResultVoid call(ReceiveParcelParams params) => _repository.receiveParcel(
      unitId: params.unitId,
      residentProfileId: params.residentProfileId,
      carrier: params.carrier,
      deliveryWay: params.deliveryWay);
}
