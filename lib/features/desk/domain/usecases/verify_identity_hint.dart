import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/desk_repository.dart';

class VerifyIdentityHintParams extends Equatable {
  const VerifyIdentityHintParams({
    required this.profileId,
    required this.last4,
    required this.birthYear,
  });

  final int profileId;
  final String last4;
  final int birthYear;

  @override
  List<Object?> get props => [profileId, last4, birthYear];
}

/// verify_identity_hint: check last 4 digits of national ID and birth year.
class VerifyIdentityHint extends UseCase<bool, VerifyIdentityHintParams> {
  const VerifyIdentityHint(this._repository);

  final DeskRepository _repository;

  @override
  ResultFuture<bool> call(VerifyIdentityHintParams params) =>
      _repository.verifyIdentityHint(
          profileId: params.profileId,
          last4: params.last4,
          birthYear: params.birthYear);
}
