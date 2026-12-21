import 'package:easy_localization/easy_localization.dart';

import '../../../core/localization/locale_keys.dart';

const List<String> foundItemMainKindCodes = ['bag', 'keys', 'phone', 'wallet'];

const List<String> foundItemAllKindCodes = [
  'bag',
  'keys',
  'phone',
  'wallet',
  'card',
  'jewellery',
  'child_item',
  'other',
];

List<String> getFoundItemMoreKindCodes() => [
      for (final code in foundItemAllKindCodes)
        if (!foundItemMainKindCodes.contains(code)) code,
    ];

bool getIsFoundItemMoreKind(String kindCode) =>
    !foundItemMainKindCodes.contains(kindCode);

String? getFoundItemMissingFieldMessage({
  required String kindCode,
  required String description,
  required String foundAtPlace,
  required String storagePlace,
}) {
  if (foundAtPlace.trim().isEmpty) {
    return LocaleKeys.deskBackendPlaceRequired.tr();
  }
  if (storagePlace.trim().isEmpty) {
    return LocaleKeys.deskFoundItemStorageRequired.tr();
  }
  if (kindCode == 'other' && description.trim().isEmpty) {
    return LocaleKeys.deskFoundItemOtherNeedsDescription.tr();
  }
  return null;
}

String getFoundItemPhotoPath({
  required int compoundId,
  required String foundItemId,
  required String fileId,
}) =>
    '$compoundId/found-items/$foundItemId/$fileId.jpg';
