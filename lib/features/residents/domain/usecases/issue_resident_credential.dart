import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class IssueResidentCredentialParams extends Equatable {
  const IssueResidentCredentialParams({
    required this.membershipId,
    required this.kind,
    this.serial,
  });

  final String membershipId;
  final String kind;
  final String? serial;

  @override
  List<Object?> get props => [membershipId, kind, serial];
}

/// issue_credential.
class IssueResidentCredential
    extends UseCase<void, IssueResidentCredentialParams> {
  const IssueResidentCredential(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(IssueResidentCredentialParams params) =>
      _repository.issueCredential(
          membershipId: params.membershipId,
          kind: params.kind,
          serial: params.serial);
}
