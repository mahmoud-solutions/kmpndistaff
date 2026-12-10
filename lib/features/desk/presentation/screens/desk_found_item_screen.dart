import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/desk_found_item/desk_found_item_body.dart';

class DeskFoundItemScreen extends StatelessWidget {
  const DeskFoundItemScreen({super.key});

  List<String> get _kinds => [
        LocaleKeys.deskFoundItemBag.tr(),
        LocaleKeys.deskFoundItemKeys.tr(),
        LocaleKeys.deskFoundItemPhone.tr(),
        LocaleKeys.deskFoundItemWallet.tr(),
        LocaleKeys.deskSampleOther.tr(),
      ];

  List<String> get _storagePlaces => [
        LocaleKeys.deskFoundItemDrawer1.tr(),
        LocaleKeys.deskFoundItemDrawer2.tr(),
        LocaleKeys.deskFoundItemSafe.tr(),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.deskHomeFoundSomething.tr()),
      body: DeskFoundItemBody(
        kinds: _kinds,
        initialKindIndex: 3,
        initialDescription: LocaleKeys.deskSampleWalletDescription.tr(),
        initialPlace: LocaleKeys.deskSampleStadiumStands.tr(),
        storagePlaces: _storagePlaces,
        initialStorageIndex: 1,
        onAddPhotoPressed: () {},
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.deskFoundItemHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskFoundItemSave.tr(),
          icon: AppIcons.archive,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
