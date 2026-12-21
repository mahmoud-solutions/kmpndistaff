import 'dart:typed_data';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/desk_repository.dart';

class PostFoundItemParams {
  const PostFoundItemParams({
    required this.compoundId,
    required this.what,
    required this.description,
    required this.foundAtPlace,
    required this.storagePlace,
    this.photoBytes,
  });

  final int compoundId;
  final String what;
  final String description;
  final String foundAtPlace;
  final String storagePlace;
  final Uint8List? photoBytes;
}

class PostFoundItemUseCase extends UseCase<void, PostFoundItemParams> {
  const PostFoundItemUseCase(this.deskRepository);

  final DeskRepository deskRepository;

  @override
  ResultVoid call(PostFoundItemParams params) => deskRepository.postFoundItem(
        compoundId: params.compoundId,
        what: params.what,
        description: params.description,
        foundAtPlace: params.foundAtPlace,
        storagePlace: params.storagePlace,
        photoBytes: params.photoBytes,
      );
}
