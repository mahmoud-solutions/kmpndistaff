import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/desk_repository.dart';

class HandOverFoundItemParams extends Equatable {
  const HandOverFoundItemParams({
    required this.foundItemId,
    required this.toProfileId,
    required this.last4,
    required this.birthYear,
  });

  final String foundItemId;
  final int toProfileId;
  final String last4;
  final int birthYear;

  @override
  List<Object?> get props => [foundItemId, toProfileId, last4, birthYear];
}

/// hand_over_found_item after verifying identity.
class HandOverFoundItem extends UseCase<void, HandOverFoundItemParams> {
  const HandOverFoundItem(this._repository);

  final DeskRepository _repository;

  @override
  ResultVoid call(HandOverFoundItemParams params) =>
      _repository.handOverFoundItem(
          foundItemId: params.foundItemId,
          toProfileId: params.toProfileId,
          last4: params.last4,
          birthYear: params.birthYear);
}
