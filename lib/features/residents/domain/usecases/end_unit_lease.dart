import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class EndUnitLeaseParams extends Equatable {
  const EndUnitLeaseParams({
    required this.membershipId,
    required this.endsOn,
    required this.ownerMovesIn,
  });

  final String membershipId;
  final String endsOn;
  final bool ownerMovesIn;

  @override
  List<Object?> get props => [membershipId, endsOn, ownerMovesIn];
}

/// end_lease.
class EndUnitLease extends UseCase<void, EndUnitLeaseParams> {
  const EndUnitLease(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(EndUnitLeaseParams params) => _repository.endLease(
      membershipId: params.membershipId,
      endsOn: params.endsOn,
      ownerMovesIn: params.ownerMovesIn);
}
