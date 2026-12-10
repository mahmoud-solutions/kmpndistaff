import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/gate_arrival_kind.dart';
import '../../domain/entities/gate_expected_pass_entity.dart';
import '../../domain/entities/gate_visit_entity.dart';
import '../../domain/usecases/get_expected_arrivals.dart';
import '../backend/gate_backend_context.dart';
import '../backend/gate_backend_texts.dart';
import '../gate_routes.dart';
import '../widgets/gate_expected/gate_expected_body.dart';

/// «الزيارات المتوقعة» with a backend: `expected_arrivals` (next 3 hours),
/// with trucks in their own section.
class StaffGateExpectedScreen extends StatelessWidget {
  const StaffGateExpectedScreen({super.key});

  static GateVisitEntity _visitOf(GateExpectedPassEntity pass) {
    final title = pass.visitorName ??
        pass.provider ??
        pass.vehicleModel ??
        GateBackendTexts.kind(pass.isTruck ? 'truck' : pass.kind);
    final icon = pass.isTruck
        ? AppIcons.truck
        : pass.kind == 'guest'
            ? null
            : GateBackendTexts.kindIcon(pass.kind);
    final at = pass.expectedAt ?? pass.windowStartsAt;
    return GateVisitEntity(
      letter: icon == null ? firstLetter(title) : null,
      icon: icon,
      title: title,
      subtitle: pass.noteToGuard ??
          GateBackendTexts.kindAndUnit(pass.kind, pass.unitName),
      time: at == null ? '' : clockOf(at),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<GateExpectedPassEntity>>(
      load: () => GateBackendContext.withCompound(
          (compoundId) => serviceLocator<GetExpectedArrivals>()(compoundId)),
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, passes, reload) {
        final upcomingPasses = [
          for (final pass in passes)
            if (!pass.isTruck) pass
        ];
        final upcoming = [for (final pass in upcomingPasses) _visitOf(pass)];
        final trucks = [
          for (final pass in passes)
            if (pass.isTruck) _visitOf(pass)
        ];
        return AppScaffold(
          hasTabBar: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GateExpectedBody(
                filters: [
                  LocaleKeys.commonAll.tr(),
                  LocaleKeys.gateExpectedFilterVisitors.tr(),
                  LocaleKeys.gateExpectedFilterWorkers.tr(),
                  LocaleKeys.gateExpectedFilterRides.tr(),
                  LocaleKeys.gateExpectedFilterDeliveries.tr(),
                  LocaleKeys.gateExpectedFilterTrucks.tr(),
                ],
                upcomingVisits: upcoming,
                trucks: trucks,
                onUpcomingPressed: (index) {
                  final pass = upcomingPasses[index];
                  if (pass.kind == 'delivery' || pass.kind == 'courier') {
                    context.push(GateRoutes.arrival(GateArrivalKind.delivery));
                  }
                },
              ),
              if (passes.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.calendarClock,
                  title: LocaleKeys.gateBackendNothingExpected.tr(),
                  line: LocaleKeys.gateBackendNothingExpectedLine.tr(),
                ),
            ],
          ),
        );
      },
    );
  }
}
