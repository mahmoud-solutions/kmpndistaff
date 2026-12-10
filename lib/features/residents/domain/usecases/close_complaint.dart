import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class CloseComplaintParams extends Equatable {
  const CloseComplaintParams({
    required this.complaintId,
    required this.closingMessage,
  });

  final String complaintId;
  final String closingMessage;

  @override
  List<Object?> get props => [complaintId, closingMessage];
}

/// close_complaint with a final message.
class CloseComplaint extends UseCase<void, CloseComplaintParams> {
  const CloseComplaint(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(CloseComplaintParams params) => _repository.closeComplaint(
      complaintId: params.complaintId, closingMessage: params.closingMessage);
}
