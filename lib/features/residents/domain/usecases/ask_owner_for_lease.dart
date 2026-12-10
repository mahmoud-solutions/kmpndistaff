import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class AskOwnerForLeaseParams extends Equatable {
  const AskOwnerForLeaseParams({
    required this.requestId,
    required this.version,
  });

  final String requestId;
  final int version;

  @override
  List<Object?> get props => [requestId, version];
}

/// ask_owner_for_lease.
class AskOwnerForLease extends UseCase<void, AskOwnerForLeaseParams> {
  const AskOwnerForLease(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(AskOwnerForLeaseParams params) => _repository
      .askOwnerForLease(requestId: params.requestId, version: params.version);
}
