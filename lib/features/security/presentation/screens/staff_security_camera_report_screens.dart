import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/presentation/selection_cubit.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_bar_chart_bar_data.dart';
import '../../../../core/widgets/app_fact_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/security_camera_entity.dart';
import '../../domain/entities/security_incident_records.dart';
import '../../domain/usecases/get_security_cameras.dart';
import '../../domain/usecases/get_security_report.dart';
import '../security_routes.dart';
import '../widgets/security_cameras/security_cameras_body.dart';
import '../widgets/security_report/security_report_body.dart';

class StaffSecurityCamerasScreen extends StatelessWidget {
  const StaffSecurityCamerasScreen({super.key});

  static const List<String> _areas = ['gates', 'club', 'garages'];

  static String _stateOf(SecurityCameraRowEntity camera) {
    if (camera.isOnline) return LocaleKeys.securityCamerasWorking.tr();
    if (camera.status == 'maintenance') {
      return LocaleKeys.securityCamerasMaintenance.tr();
    }
    final since = camera.lastSeenAt;
    return since == null
        ? LocaleKeys.securityCamerasStopped.tr()
        : LocaleKeys.securityCamerasStoppedSince
            .tr(namedArgs: {'time': formatClock(clockOf(since))});
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.securityCamerasTitle.tr());
    return AppLoadView<List<SecurityCameraRowEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetSecurityCameras>()(compoundId)),
      backRow: backRow,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, cameras, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, areaIndex) {
            final area = _areas[areaIndex];
            final inArea = [
              for (final camera in cameras)
                if (camera.area == area) camera,
            ];
            final stopped =
                inArea.where((camera) => camera.status == 'offline').firstOrNull;
            return AppScaffold(
              backRow: backRow,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SecurityCamerasBody(
                    selectedIndex: areaIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    filters: [
                      for (final (key, code) in [
                        (LocaleKeys.securityCamerasFilterGates, 'gates'),
                        (LocaleKeys.securityCamerasFilterClub, 'club'),
                        (LocaleKeys.securityCamerasFilterGarages, 'garages'),
                      ])
                        '${key.tr()} ${ltrIsolate('${cameras.where((camera) => camera.area == code).length}')}',
                    ],
                    stoppedCameraName: stopped?.name,
                    stoppedSince: stopped?.lastSeenAt == null
                        ? ''
                        : clockOf(stopped!.lastSeenAt!),
                    cameras: [
                      for (final camera in inArea)
                        SecurityCameraEntity(
                          id: camera.id,
                          name: camera.name,
                          state: _stateOf(camera),
                          isLive: camera.isOnline,
                        ),
                    ],
                    onOpenPressed: (camera) =>
                        context.push(SecurityRoutes.cameraLive(camera.id)),
                  ),
                  if (inArea.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.videoOff,
                      title: LocaleKeys.securityCamerasEmpty.tr(),
                      line: '',
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

typedef _Reports = Map<SecurityReportRange, SecurityReportEntity>;

class StaffSecurityReportScreen extends StatelessWidget {
  const StaffSecurityReportScreen({super.key});

  static ResultFuture<_Reports> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final range in SecurityReportRange.values)
            serviceLocator<GetSecurityReport>()(
                GetSecurityReportParams(compoundId: compoundId, range: range)),
        ]);
        final reports = <SecurityReportRange, SecurityReportEntity>{};
        for (var i = 0; i < results.length; i++) {
          final failure = results[i].getLeft().toNullable();
          if (failure != null) return Left(failure);
          reports[SecurityReportRange.values[i]] =
              results[i].getOrElse((_) => const SecurityReportEntity());
        }
        return Right(reports);
      });

  static String _progress(int done, int total) => LocaleKeys.commonProgress
      .tr(namedArgs: {'done': ltrIsolate('$done'), 'total': ltrIsolate('$total')});

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.securityReportTitle.tr());
    return AppLoadView<_Reports>(
      load: _loadAll,
      backRow: backRow,
      refreshEvery: const Duration(minutes: 5),
      builder: (context, reports, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, rangeIndex) {
            final report = reports[SecurityReportRange.values[rangeIndex]] ??
                const SecurityReportEntity();
            return AppScaffold(
              backRow: backRow,
              body: SecurityReportBody(
                selectedIndex: rangeIndex,
                onPeriodSelected: context.read<SelectionCubit>().select,
                periods: [
                  LocaleKeys.securityReportToday.tr(),
                  LocaleKeys.securityReportWeek.tr(),
                  LocaleKeys.securityReportMonth.tr(),
                ],
                bars: [
                  for (var hour = 0; hour < report.entriesByHour.length; hour++)
                    AppBarChartBarData(
                      label: '$hour',
                      value: report.entriesByHour[hour],
                      showsLabel: hour % 3 == 0,
                    ),
                ],
                facts: [
                  AppFactData(
                      number: '${report.entriesTotal}',
                      words: LocaleKeys.securityReportFactEntries.tr()),
                  AppFactData(
                      number: '${report.refusalsTotal}',
                      words: LocaleKeys.securityReportFactRefusals.tr()),
                  AppFactData(
                      number: '${report.incidentsTotal}',
                      words: LocaleKeys.securityReportFactIncidents.tr(
                          namedArgs: {
                            'closed': ltrIsolate('${report.incidentsClosed}')
                          })),
                  AppFactData(
                      number: _progress(
                          report.patrolsCompleted, report.patrolsTotal),
                      words: LocaleKeys.securityReportFactPatrols.tr()),
                  AppFactData(
                      number:
                          _progress(report.shiftsStarted, report.shiftsTotal),
                      words: LocaleKeys.securityReportFactShifts.tr()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
