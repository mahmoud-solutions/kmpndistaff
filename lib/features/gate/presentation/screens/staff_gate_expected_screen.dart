import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/presentation/selection_cubit.dart';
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
/// with trucks in their own section. The chosen filter chip lives in a
/// [SelectionCubit], started from the route's `?filter=`.
class StaffGateExpectedScreen extends StatelessWidget {
  const StaffGateExpectedScreen({super.key, this.initialFilter});

  /// `?filter=` of the route: visitors, workers, rides, deliveries, trucks.
  final String? initialFilter;

  static const filterKeys = [
    'all',
    'visitors',
    'workers',
    'rides',
    'deliveries',
    'trucks'
  ];

  static int _indexOf(String? filterKey) {
    final index = filterKeys.indexOf(filterKey ?? '');
    return index < 0 ? 0 : index;
  }

  static bool _matches(GateExpectedPassEntity pass, int filter) =>
      switch (filter) {
        1 => const ['guest', 'booking_guest', 'vehicle', 'emergency_access']
            .contains(pass.kind),
        2 => pass.kind == 'worker',
        3 => pass.kind == 'ride',
        4 => const ['delivery', 'market_delivery', 'courier']
            .contains(pass.kind),
        _ => true,
      };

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
    // A new route filter (the delivery button) starts a new selection.
    return BlocProvider(
      key: ValueKey(initialFilter),
      create: (_) => SelectionCubit(_indexOf(initialFilter)),
      child: AppLoadView<List<GateExpectedPassEntity>>(
        load: () => GateBackendContext.withCompound(
            (compoundId) => serviceLocator<GetExpectedArrivals>()(compoundId)),
        hasTabBar: true,
        refreshEvery: const Duration(minutes: 1),
        builder: (context, passes, reload) =>
            BlocBuilder<SelectionCubit, int>(
          builder: (context, filter) => _buildList(context, passes, filter),
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<GateExpectedPassEntity> passes,
    int filter,
  ) {
    final upcomingPasses = [
      for (final pass in passes)
        if (!pass.isTruck && filter != 5 && _matches(pass, filter)) pass
    ];
    final upcoming = [for (final pass in upcomingPasses) _visitOf(pass)];
    final trucks = [
      for (final pass in passes)
        if (pass.isTruck && (filter == 0 || filter == 5)) _visitOf(pass)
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
            initialFilterIndex: filter,
            onFilterSelected: context.read<SelectionCubit>().select,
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
  }
}
