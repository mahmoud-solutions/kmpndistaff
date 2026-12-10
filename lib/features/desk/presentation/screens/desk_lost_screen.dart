import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/desk_lost_item_entity.dart';
import '../desk_routes.dart';
import '../widgets/desk_lost/desk_lost_body.dart';

class DeskLostScreen extends StatelessWidget {
  const DeskLostScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.deskLostFilterStored.tr(),
        LocaleKeys.deskLostFilterHandedOver.tr(),
      ];

  List<DeskLostItemEntity> get _items => [
        DeskLostItemEntity(
          id: 'blue-bag',
          icon: AppIcons.backpack,
          title: LocaleKeys.deskSampleBlueBag.tr(),
          line: LocaleKeys.deskSampleBlueBagLine.tr(),
          foundWhen: LocaleKeys.deskSampleYesterday.tr(),
        ),
        DeskLostItemEntity(
          id: 'car-keys',
          icon: AppIcons.keyRound,
          title: LocaleKeys.deskSampleCarKeys.tr(),
          line: LocaleKeys.deskSampleCarKeysLine.tr(),
          foundWhen: LocaleKeys.deskSampleSunday.tr(),
        ),
        DeskLostItemEntity(
          id: 'black-phone',
          icon: AppIcons.smartphone,
          title: LocaleKeys.deskSampleBlackPhone.tr(),
          line: LocaleKeys.deskSampleBlackPhoneLine.tr(),
          foundWhen: LocaleKeys.commonToday.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: DeskLostBody(
        requestTitle: LocaleKeys.deskSampleRequestTitle.tr(),
        requestLine: LocaleKeys.deskSampleRequestLine.tr(),
        filters: _filters,
        items: _items,
        onMatchPressed: () => context.push(DeskRoutes.match('hala-blue-bag')),
      ),
    );
  }
}
