import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/residents_backend_entities.dart';
import '../repositories/residents_repository.dart';

class GetComplaintsParams extends Equatable {
  const GetComplaintsParams({
    required this.compoundId,
    required this.status,
  });

  final int compoundId;
  final String status;

  @override
  List<Object?> get props => [compoundId, status];
}

/// complaints_list: open or closed.
class GetComplaints
    extends UseCase<List<ComplaintRowEntity>, GetComplaintsParams> {
  const GetComplaints(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<ComplaintRowEntity>> call(GetComplaintsParams params) =>
      _repository.getComplaints(
          compoundId: params.compoundId, status: params.status);
}
