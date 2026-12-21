import 'dart:typed_data';

sealed class DeskFoundItemState {
  const DeskFoundItemState({required this.kindCode, this.photoBytes});

  final String kindCode;
  final Uint8List? photoBytes;
}

final class DeskFoundItemInitialState extends DeskFoundItemState {
  const DeskFoundItemInitialState({super.kindCode = 'bag', super.photoBytes});
}

final class DeskFoundItemLoadingState extends DeskFoundItemState {
  const DeskFoundItemLoadingState({required super.kindCode, super.photoBytes});
}

final class DeskFoundItemSuccessState extends DeskFoundItemState {
  const DeskFoundItemSuccessState({required super.kindCode, super.photoBytes});
}

final class DeskFoundItemFailureState extends DeskFoundItemState {
  const DeskFoundItemFailureState({
    required this.message,
    required super.kindCode,
    super.photoBytes,
  });

  final String message;
}
