import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class PostComplaintMessageParams extends Equatable {
  const PostComplaintMessageParams({
    required this.complaintId,
    required this.body,
  });

  final String complaintId;
  final String body;

  @override
  List<Object?> get props => [complaintId, body];
}

/// post_complaint_message.
class PostComplaintMessage extends UseCase<void, PostComplaintMessageParams> {
  const PostComplaintMessage(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(PostComplaintMessageParams params) => _repository
      .postComplaintMessage(complaintId: params.complaintId, body: params.body);
}
