import 'package:easy_localization/easy_localization.dart';

import '../../../../core/localization/locale_keys.dart';

abstract final class DeskFoundItemTexts {
  static const List<String> kindCodes = [
    'bag',
    'keys',
    'phone',
    'wallet',
    'card',
    'jewellery',
    'child_item',
    'other',
  ];

  static String kind(String code) => switch (code) {
        'bag' => LocaleKeys.deskFoundItemBag.tr(),
        'keys' => LocaleKeys.deskFoundItemKeys.tr(),
        'phone' => LocaleKeys.deskFoundItemPhone.tr(),
        'wallet' => LocaleKeys.deskFoundItemWallet.tr(),
        'card' => LocaleKeys.deskFoundItemCard.tr(),
        'jewellery' => LocaleKeys.deskFoundItemJewellery.tr(),
        'child_item' => LocaleKeys.deskFoundItemChildItem.tr(),
        _ => LocaleKeys.deskSampleOther.tr(),
      };
}
