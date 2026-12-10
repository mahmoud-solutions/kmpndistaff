import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class BlockResidentCredentialParams extends Equatable {
  const BlockResidentCredentialParams({
    required this.credentialId,
    required this.reason,
    required this.replacement,
  });

  final String credentialId;
  final String reason;
  final bool replacement;

  @override
  List<Object?> get props => [credentialId, reason, replacement];
}

/// block_credential.
class BlockResidentCredential
    extends UseCase<void, BlockResidentCredentialParams> {
  const BlockResidentCredential(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(BlockResidentCredentialParams params) =>
      _repository.blockCredential(
          credentialId: params.credentialId,
          reason: params.reason,
          replacement: params.replacement);
}
