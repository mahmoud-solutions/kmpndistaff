import 'package:flutter_bloc/flutter_bloc.dart';

import '../../network/storage_files.dart';
import '../../result/result.dart';
import 'storage_photo_state.dart';

class StoragePhotoCubit extends Cubit<StoragePhotoState> {
  StoragePhotoCubit(this.storageFiles,
      {required this.bucket, required this.path})
      : super(const StoragePhotoInitialState());

  final StorageFiles storageFiles;
  final String bucket;
  final String path;

  Future<void> getPhotoUrl() async {
    emit(const StoragePhotoLoadingState());
    final result = await runAndCatchFailure(
        () => storageFiles.signedUrl(bucket: bucket, path: path));
    result.fold(
      (_) => emit(const StoragePhotoFailureState()),
      (url) => emit(StoragePhotoSuccessState(url: url)),
    );
  }
}
