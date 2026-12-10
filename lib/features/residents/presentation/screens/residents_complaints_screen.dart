import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/residents_complaint_entity.dart';
import '../residents_routes.dart';
import '../widgets/residents_complaints/residents_complaints_body.dart';

class ResidentsComplaintsScreen extends StatelessWidget {
  const ResidentsComplaintsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.residentsComplaintsOpen.tr(),
        LocaleKeys.residentsComplaintsClosed.tr()
      ];

  String _from(String name) =>
      LocaleKeys.residentsComplaintsFrom.tr(namedArgs: {'name': name});

  List<ResidentsComplaintEntity> get _complaints => [
        ResidentsComplaintEntity(
          id: 'night-noise',
          icon: AppIcons.volume2,
          title: LocaleKeys.residentsSampleNoiseTitle.tr(),
          from: _from(LocaleKeys.residentsSampleLostCardLine.tr()),
          time: LocaleKeys.residentsSampleTwoDaysAgo.tr(),
        ),
        ResidentsComplaintEntity(
          id: 'dog',
          icon: AppIcons.dog,
          title: LocaleKeys.residentsSampleDogTitle.tr(),
          from: _from(LocaleKeys.residentsSampleOmarUnit.tr()),
          time: LocaleKeys.residentsSampleYesterday.tr(),
        ),
        ResidentsComplaintEntity(
          id: 'garage-car',
          icon: AppIcons.car,
          title: LocaleKeys.residentsSampleCarTitle.tr(),
          from: _from(LocaleKeys.residentsSampleHalaUnit.tr()),
          time: LocaleKeys.commonToday.tr(),
        ),
        ResidentsComplaintEntity(
          id: 'rubbish',
          icon: AppIcons.trash2,
          title: LocaleKeys.residentsSampleTrashTitle.tr(),
          from: _from(LocaleKeys.residentsSampleKarimUnit.tr()),
          time: LocaleKeys.commonToday.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: ResidentsComplaintsBody(
        filters: _filters,
        complaints: _complaints,
        onComplaintPressed: (complaint) =>
            context.push(ResidentsRoutes.complaint(complaint.id)),
      ),
    );
  }
}
