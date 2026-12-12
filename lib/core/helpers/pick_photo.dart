import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

enum PickPhotoOutcome { picked, cancelled, failed }

Future<(PickPhotoOutcome, Uint8List?)> pickPhotoBytes() async {
  final picker = ImagePicker();
  XFile? photo;
  try {
    photo = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1600,
      imageQuality: 70,
    );
  } catch (_) {
    try {
      photo = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 70,
      );
    } catch (_) {
      return (PickPhotoOutcome.failed, null);
    }
  }
  if (photo == null) return (PickPhotoOutcome.cancelled, null);
  return (PickPhotoOutcome.picked, await photo.readAsBytes());
}
