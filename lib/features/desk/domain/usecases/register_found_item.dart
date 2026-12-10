import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/desk_repository.dart';

class RegisterFoundItemParams extends Equatable {
  const RegisterFoundItemParams({
    required this.compoundId,
    required this.what,
    required this.description,
    required this.foundAtPlace,
    required this.storagePlace,
  });

  final int compoundId;
  final String what;
  final String description;
  final String foundAtPlace;
  final String storagePlace;

  @override
  List<Object?> get props =>
      [compoundId, what, description, foundAtPlace, storagePlace];
}

/// register_found_item.
class RegisterFoundItem extends UseCase<void, RegisterFoundItemParams> {
  const RegisterFoundItem(this._repository);

  final DeskRepository _repository;

  @override
  ResultVoid call(RegisterFoundItemParams params) =>
      _repository.registerFoundItem(
          compoundId: params.compoundId,
          what: params.what,
          description: params.description,
          foundAtPlace: params.foundAtPlace,
          storagePlace: params.storagePlace);
}
