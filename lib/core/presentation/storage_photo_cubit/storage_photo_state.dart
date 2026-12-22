sealed class StoragePhotoState {
  const StoragePhotoState();
}

final class StoragePhotoInitialState extends StoragePhotoState {
  const StoragePhotoInitialState();
}

final class StoragePhotoLoadingState extends StoragePhotoState {
  const StoragePhotoLoadingState();
}

final class StoragePhotoSuccessState extends StoragePhotoState {
  const StoragePhotoSuccessState({required this.url});

  final String url;
}

final class StoragePhotoFailureState extends StoragePhotoState {
  const StoragePhotoFailureState();
}
