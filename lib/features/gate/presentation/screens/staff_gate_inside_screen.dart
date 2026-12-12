import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/presentation/selection_cubit.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../domain/entities/gate_inside_counts_entity.dart';
import '../../domain/entities/gate_inside_entry_entity.dart';
import '../../domain/entities/gate_visit_entity.dart';
import '../../domain/usecases/get_inside_now.dart';
import '../../domain/usecases/get_inside_now_counts.dart';
import '../backend/gate_backend_context.dart';
import '../backend/gate_backend_texts.dart';
import '../widgets/gate_inside/gate_inside_body.dart';

typedef _InsideBoard = (GateInsideCountsEntity, List<GateInsideEntryEntity>);

/// «داخل الكمبوند» with a backend: `inside_now` and `inside_now_counts`.
/// There is no check-out: people leave the list when their time ends.
/// The over-time banner and «متأخر» marks were taken out on request. The
/// chosen filter chip lives in a [SelectionCubit].
class StaffGateInsideScreen extends StatelessWidget {
  const StaffGateInsideScreen({super.key});

  /// Index 0 is all, then the chips in order: visitors, workers, cars,
  /// deliveries.
  static const _filterCategories = [
    null,
    GateInsideCategory.visitors,
    GateInsideCategory.workers,
    GateInsideCategory.cars,
    GateInsideCategory.deliveries,
  ];

  static ResultFuture<_InsideBoard> _load() =>
      GateBackendContext.withCompound((compoundId) async {
        final counts = serviceLocator<GetInsideNowCounts>()(compoundId);
        final entries = serviceLocator<GetInsideNow>()(compoundId);
        final countsResult = await counts;
        final entriesResult = await entries;
        final failure = countsResult.getLeft().toNullable() ??
            entriesResult.getLeft().toNullable();
        if (failure != null) return Left(failure);
        return Right((
          countsResult.getOrElse((_) => const GateInsideCountsEntity()),
          entriesResult.getOrElse((_) => const []),
        ));
      });

  static IconData? _iconOf(GateInsideCategory category) => switch (category) {
        GateInsideCategory.cars => AppIcons.car,
        GateInsideCategory.deliveries => AppIcons.package,
        GateInsideCategory.workers || GateInsideCategory.visitors => null,
      };

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SelectionCubit(),
      child: AppLoadView<_InsideBoard>(
        load: _load,
        hasTabBar: true,
        refreshEvery: const Duration(seconds: 30),
        builder: (context, board, reload) =>
            BlocBuilder<SelectionCubit, int>(
          builder: (context, filter) =>
              _buildBoard(context, board, filter),
        ),
      ),
    );
  }

  Widget _buildBoard(BuildContext context, _InsideBoard board, int filter) {
    final (counts, entries) = board;
    final category = _filterCategories[filter];
    return AppScaffold(
      hasTabBar: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateInsideBody(
            totalCount: counts.total,
            onFilterSelected: context.read<SelectionCubit>().select,
            filters: [
              LocaleKeys.gateInsideFilterAll
                  .tr(namedArgs: {'count': ltrIsolate('${counts.total}')}),
              LocaleKeys.gateInsideFilterVisitors.tr(
                  namedArgs: {'count': ltrIsolate('${counts.visitors}')}),
              LocaleKeys.gateInsideFilterWorkers.tr(
                  namedArgs: {'count': ltrIsolate('${counts.workers}')}),
              LocaleKeys.gateInsideFilterCars
                  .tr(namedArgs: {'count': ltrIsolate('${counts.cars}')}),
              LocaleKeys.gateInsideFilterDeliveries.tr(
                  namedArgs: {'count': ltrIsolate('${counts.deliveries}')}),
            ],
            visits: [
              for (final entry in entries)
                if (category == null || entry.category == category)
                GateVisitEntity(
                  letter: _iconOf(entry.category) == null
                      ? firstLetter(entry.label)
                      : null,
                  icon: _iconOf(entry.category),
                  title: entry.label,
                  subtitle: GateBackendTexts.kind(switch (entry.category) {
                    GateInsideCategory.workers => 'worker',
                    GateInsideCategory.cars => 'vehicle',
                    GateInsideCategory.deliveries => 'delivery',
                    GateInsideCategory.visitors => 'guest',
                  }),
                  time: GateBackendTexts.timeAgo(entry.enteredAt),
                ),
            ],
          ),
          if (entries.isEmpty)
            AppStatusBody.message(
              icon: AppIcons.users,
              title: LocaleKeys.gateBackendNobodyInside.tr(),
              line: LocaleKeys.gateBackendNobodyInsideLine.tr(),
            ),
        ],
      ),
    );
  }
}
