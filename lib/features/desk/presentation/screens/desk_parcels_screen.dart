import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/desk_parcel_entity.dart';
import '../desk_routes.dart';
import '../widgets/desk_parcels/desk_parcels_body.dart';

class DeskParcelsScreen extends StatelessWidget {
  const DeskParcelsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.deskParcelsFilterWaiting.tr(),
        LocaleKeys.deskParcelsFilterOnTheWay.tr(),
        LocaleKeys.deskParcelsFilterDelivered.tr(),
      ];

  List<DeskParcelEntity> get _parcels => [
        DeskParcelEntity(
          id: 'bosta-sara',
          residentName: LocaleKeys.deskSampleSaraName.tr(),
          carrier: LocaleKeys.deskSampleBosta.tr(),
          unit: LocaleKeys.deskSampleFlat4a.tr(),
          receivedAgo: LocaleKeys.deskSampleTwoDaysAgo.tr(),
        ),
        DeskParcelEntity(
          id: 'amazon-omar',
          residentName: LocaleKeys.deskSampleOmarName.tr(),
          carrier: LocaleKeys.deskSampleAmazon.tr(),
          unit: LocaleKeys.deskSampleVilla27.tr(),
          receivedAgo: LocaleKeys.deskSampleAnHourAgo.tr(),
        ),
        DeskParcelEntity(
          id: 'aramex-mona',
          residentName: LocaleKeys.deskSampleMonaName.tr(),
          carrier: LocaleKeys.deskSampleAramex.tr(),
          unit: LocaleKeys.deskSampleFlat8a.tr(),
          receivedAgo: LocaleKeys.deskSampleThreeHoursAgo.tr(),
        ),
        DeskParcelEntity(
          id: 'noon-karim',
          residentName: LocaleKeys.deskSampleKarimName.tr(),
          carrier: LocaleKeys.deskSampleNoon.tr(),
          unit: LocaleKeys.deskSampleFlat5b.tr(),
          receivedAgo: LocaleKeys.deskSampleTwentyMinutesAgo.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: DeskParcelsBody(
        filters: _filters,
        parcels: _parcels,
        onParcelPressed: (parcel) => context.push(DeskRoutes.parcel(parcel.id)),
      ),
    );
  }
}
