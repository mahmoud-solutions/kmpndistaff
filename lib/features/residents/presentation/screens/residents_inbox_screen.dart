import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/residents_inbox_item_entity.dart';
import '../../domain/entities/residents_inbox_kind.dart';
import '../residents_routes.dart';
import '../widgets/residents_inbox/residents_inbox_body.dart';

class ResidentsInboxScreen extends StatelessWidget {
  const ResidentsInboxScreen({super.key});

  List<ResidentsInboxItemEntity> get _items => [
        ResidentsInboxItemEntity(
          id: 'youssef-nabil',
          kind: ResidentsInboxKind.registration,
          icon: AppIcons.userPlus,
          title: LocaleKeys.residentsSampleRegistrationTitle.tr(),
          line: LocaleKeys.residentsSampleRegistrationLine.tr(),
          time: formatClock('10:20'),
        ),
        ResidentsInboxItemEntity(
          id: 'kids-bike',
          kind: ResidentsInboxKind.classifiedAd,
          icon: AppIcons.tag,
          title: LocaleKeys.residentsSampleAdTitle.tr(),
          line: LocaleKeys.residentsSampleAdLine.tr(),
          time: formatClock('09:45'),
        ),
        ResidentsInboxItemEntity(
          id: 'mona-card',
          kind: ResidentsInboxKind.lostCard,
          icon: AppIcons.creditCard,
          title: LocaleKeys.residentsSampleLostCardTitle.tr(),
          line: LocaleKeys.residentsSampleLostCardLine.tr(),
          time: formatClock('09:10'),
        ),
        ResidentsInboxItemEntity(
          id: 'flat-5b-tenant',
          kind: ResidentsInboxKind.tenantRequest,
          icon: AppIcons.keyRound,
          title: LocaleKeys.residentsSampleTenantTitle.tr(),
          line: LocaleKeys.residentsSampleTenantLine.tr(),
          time: LocaleKeys.residentsSampleYesterday.tr(),
        ),
      ];

  void _open(BuildContext context, ResidentsInboxItemEntity item) {
    switch (item.kind) {
      case ResidentsInboxKind.registration:
        context.push(ResidentsRoutes.registration(item.id));
      case ResidentsInboxKind.tenantRequest:
        context.push(ResidentsRoutes.tenantRequest(item.id));
      case ResidentsInboxKind.classifiedAd:
        context.push(ResidentsRoutes.ad(item.id));
      case ResidentsInboxKind.lostCard:
        context.push(ResidentsRoutes.inboxBlockCard(item.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: ResidentsInboxBody(
        staffName: LocaleKeys.rolesResidentsStaff.tr(),
        roleLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.rolesResidentsTitle.tr(),
            'post': LocaleKeys.rolesResidentsPost.tr()
          },
        ),
        toReviewCount: 2,
        openComplaintsCount: 5,
        items: _items,
        onOpenComplaintsPressed: () => context.go(ResidentsRoutes.complaints),
        onItemPressed: (item) => _open(context, item),
      ),
    );
  }
}
