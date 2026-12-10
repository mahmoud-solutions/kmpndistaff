import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class DecideListingParams extends Equatable {
  const DecideListingParams({
    required this.listingId,
    required this.publish,
    this.reason,
  });

  final String listingId;
  final bool publish;
  final String? reason;

  @override
  List<Object?> get props => [listingId, publish, reason];
}

/// decide_listing: publish or reject with a reason.
class DecideListing extends UseCase<void, DecideListingParams> {
  const DecideListing(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(DecideListingParams params) => _repository.decideListing(
      listingId: params.listingId,
      publish: params.publish,
      reason: params.reason);
}
