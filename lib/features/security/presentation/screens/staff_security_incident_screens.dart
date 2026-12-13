import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/helpers/open_map.dart';
import '../../../../core/helpers/pick_photo.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/location/location_picker_screen.dart';
import '../../../../core/presentation/selection_cubit.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_small_pill_button.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/security_backend_entities.dart';
import '../../domain/entities/security_incident_records.dart';
import '../../domain/usecases/close_incident.dart';
import '../../domain/usecases/get_security_incident_detail.dart';
import '../../domain/usecases/get_security_incidents.dart';
import '../../domain/usecases/report_security_incident.dart';
import '../cubit/security_close_incident_cubit.dart';
import '../cubit/security_new_incident_cubit.dart';
import '../helpers/security_call.dart';
import '../helpers/security_incident_texts.dart';
import '../security_routes.dart';
import '../widgets/security_incident/security_incident_actions_widget.dart';
import '../widgets/security_incident/security_incident_body.dart';
import '../widgets/security_incident/security_incident_close_sheet_widget.dart';
import '../widgets/security_incidents/security_incidents_body.dart';
import '../widgets/security_new_incident/security_new_incident_body.dart';

typedef _IncidentPages = (SecurityIncidentsPageEntity, SecurityIncidentsPageEntity);

class StaffSecurityIncidentsScreen extends StatelessWidget {
  const StaffSecurityIncidentsScreen({super.key});

  static ResultFuture<_IncidentPages> _loadBoth() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          serviceLocator<GetSecurityIncidents>()(
              GetSecurityIncidentsParams(compoundId: compoundId, isOpen: true)),
          serviceLocator<GetSecurityIncidents>()(GetSecurityIncidentsParams(
              compoundId: compoundId, isOpen: false)),
        ]);
        for (final result in results) {
          final failure = result.getLeft().toNullable();
          if (failure != null) return Left(failure);
        }
        return Right((
          results[0].getOrElse((_) => const SecurityIncidentsPageEntity()),
          results[1].getOrElse((_) => const SecurityIncidentsPageEntity()),
        ));
      });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<_IncidentPages>(
      load: _loadBoth,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, pages, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, tabIndex) {
            final (open, closed) = pages;
            final page = tabIndex == 0 ? open : closed;
            final rows = page.items;
            return AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SecurityIncidentsBody(
                    selectedIndex: tabIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    filters: [
                      LocaleKeys.securityIncidentsOpen.tr(
                          namedArgs: {'count': ltrIsolate('${open.openCount}')}),
                      LocaleKeys.securityIncidentsClosed.tr(namedArgs: {
                        'count': ltrIsolate('${open.closedCount}')
                      }),
                    ],
                    incidents: [
                      for (final row in rows) SecurityIncidentTexts.entityOf(row),
                    ],
                    onNewIncidentPressed: () async {
                      await context.push(SecurityRoutes.newIncident);
                      await reload();
                    },
                    onIncidentPressed: (incident) async {
                      await context.push(SecurityRoutes.incident(incident.id));
                      await reload();
                    },
                  ),
                  if (rows.isEmpty)
                    AppStatusBody.message(
                      icon: tabIndex == 0 ? AppIcons.shieldCheck : AppIcons.archive,
                      title: tabIndex == 0
                          ? LocaleKeys.securityIncidentsEmptyOpen.tr()
                          : LocaleKeys.securityIncidentsEmptyClosed.tr(),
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

class StaffSecurityIncidentScreen extends StatelessWidget {
  const StaffSecurityIncidentScreen({super.key, required this.incidentId});

  final String incidentId;

  Future<void> _openCloseSheet(
    BuildContext context,
    SecurityIncidentDetailEntity detail,
    Future<void> Function() reload,
  ) async {
    final isClosed = await showAppFloatingSheet<bool>(
      context,
      builder: (sheetContext) => BlocProvider(
        create: (_) => SecurityCloseIncidentCubit(),
        child: Builder(
          builder: (cubitContext) => AppBackendAction(
            builder: (actionContext, isBusy, send) {
              final cubit = cubitContext.read<SecurityCloseIncidentCubit>();
              return SecurityIncidentCloseSheetWidget(
                line: LocaleKeys.securityIncidentCloseQuestion.tr(),
                outcomes: [
                  LocaleKeys.securityIncidentOutcomeSolved.tr(),
                  LocaleKeys.securityIncidentOutcomeNotSolved.tr(),
                ],
                onOutcomeSelected: cubit.selectOutcome,
                noteController: cubit.noteController,
                isBusy: isBusy,
                onCancelPressed: () => Navigator.pop(sheetContext),
                onClosePressed: () => send<void>(
                  () => serviceLocator<CloseIncident>()(CloseIncidentParams(
                    incidentId: detail.id,
                    outcomeCode:
                        SecurityIncidentTexts.closeOutcomes[cubit.state],
                    note: cubit.noteController.text,
                  )),
                  onSuccess: (_) => Navigator.pop(sheetContext, true),
                ),
              );
            },
          ),
        ),
      ),
    );
    if (isClosed != true || !context.mounted) return;
    context.showAppMessage(LocaleKeys.securityIncidentClosedDone.tr());
    await reload();
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.securityIncidentTitle.tr());
    final id = int.tryParse(incidentId) ?? 0;
    return AppLoadView<SecurityIncidentDetailEntity>(
      load: () => serviceLocator<GetSecurityIncidentDetail>()(id),
      backRow: backRow,
      builder: (context, detail, reload) {
        final reporter = detail.reporterName ??
            LocaleKeys.securityIncidentUnknownReporter.tr();
        final incident = SecurityIncidentTexts.entityOf(
          SecurityIncidentRowEntity(
            id: detail.id,
            typeCode: detail.typeCode,
            place: detail.place,
            status: detail.status,
            createdAt: detail.createdAt,
            reporterName: reporter,
            plate: detail.plate,
          ),
        );
        return AppScaffold(
          backRow: backRow,
          body: SecurityIncidentBody(
            incident: incident,
            place: detail.place,
            photosLabel:
                SecurityIncidentTexts.photosLabel(detail.photoPaths.length),
            description: detail.description,
            statusLabel: detail.isOpen
                ? null
                : SecurityIncidentTexts.outcomeTitle(detail.outcomeCode),
            extraLines: [
              if (detail.hasCoordinates)
                AppInfoLineData(
                  icon: AppIcons.map,
                  label: LocaleKeys.securityIncidentMap.tr(),
                  value: LocaleKeys.securityIncidentMapLine.tr(),
                  trailing: AppSmallPillButton(
                    label: LocaleKeys.securityIncidentOpenMap.tr(),
                    icon: AppIcons.externalLink,
                    isFilled: false,
                    onPressed: () async {
                      final isOpened = await openInGoogleMaps(
                        latitude: detail.latitude,
                        longitude: detail.longitude,
                      );
                      if (!isOpened && context.mounted) {
                        context.showAppMessage(
                            LocaleKeys.securityIncidentMapFailed.tr());
                      }
                    },
                  ),
                ),
              if (detail.gateName case final gate?)
                AppInfoLineData(
                    icon: AppIcons.doorOpen,
                    label: LocaleKeys.securityIncidentGate.tr(),
                    value: gate),
              if (detail.patrolPointName case final point?)
                AppInfoLineData(
                    icon: AppIcons.route,
                    label: LocaleKeys.securityIncidentPoint.tr(),
                    value: point),
              if (!detail.isOpen &&
                  (detail.resolutionNotes?.trim().isNotEmpty ?? false))
                AppInfoLineData(
                    icon: AppIcons.circleCheck,
                    label: LocaleKeys.securityIncidentOutcome.tr(),
                    value: detail.resolutionNotes!.trim()),
            ],
          ),
          pinned: detail.isOpen
              ? SecurityIncidentActionsWidget(
                  reporterName: reporter,
                  reporterFirstName: reporter.split(' ').first,
                  onCallPressed: () =>
                      callSecurityContact(context, detail.reporterPhone),
                  onCameraPressed: () => context.push(SecurityRoutes.cameras),
                  onClosePressed: () =>
                      _openCloseSheet(context, detail, reload),
                )
              : AppPinnedActions(
                  primary: AppPrimaryButton(
                    label: LocaleKeys.securityIncidentCallName
                        .tr(namedArgs: {'name': reporter.split(' ').first}),
                    icon: AppIcons.phone,
                    onPressed: () =>
                        callSecurityContact(context, detail.reporterPhone),
                  ),
                ),
        );
      },
    );
  }
}

class StaffSecurityNewIncidentScreen extends StatelessWidget {
  const StaffSecurityNewIncidentScreen({super.key});

  Future<void> _attachPhoto(BuildContext context) async {
    final cubit = context.read<SecurityNewIncidentCubit>();
    if (!cubit.canAddPhoto) {
      context.showAppMessage(LocaleKeys.gateReportPhotoLimit.tr());
      return;
    }
    final (outcome, bytes) = await pickPhotoBytes(context);
    if (!context.mounted) return;
    switch (outcome) {
      case PickPhotoOutcome.picked:
        if (bytes != null) cubit.addPhoto(bytes);
      case PickPhotoOutcome.failed:
        context.showAppMessage(LocaleKeys.gateReportPhotoFailed.tr());
      case PickPhotoOutcome.cancelled:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SecurityNewIncidentCubit(),
      child: BlocBuilder<SecurityNewIncidentCubit, SecurityNewIncidentState>(
        builder: (context, form) {
          final cubit = context.read<SecurityNewIncidentCubit>();
          return AppBackendAction(
            builder: (context, isBusy, send) => AppScaffold(
              backRow:
                  AppBackRow(title: LocaleKeys.securityNewIncidentTitle.tr()),
              body: SecurityNewIncidentBody(
                types: [
                  LocaleKeys.securityNewIncidentTypeSecurity.tr(),
                  LocaleKeys.securityNewIncidentTypeSafety.tr(),
                  LocaleKeys.securityNewIncidentTypeDamage.tr(),
                  LocaleKeys.securityNewIncidentTypeFire.tr(),
                  LocaleKeys.securityTypesOtherProblem.tr(),
                ],
                presets: const [],
                duplicateLine: '',
                initialPlace: '',
                showDuplicateNotice: false,
                onTypeSelected: cubit.selectType,
                placeController: cubit.placeController,
                onPlacePressed: isBusy
                    ? null
                    : () async {
                        final picked = await pickLocation(
                          context,
                          initial: cubit.location,
                        );
                        if (picked != null) cubit.setLocation(picked);
                      },
                detailsController: cubit.detailsController,
                photos: form.photos,
                onAttachPhotoPressed:
                    isBusy ? null : () => _attachPhoto(context),
                onRemovePhoto: isBusy ? null : cubit.removePhoto,
                initialNotify: form.notifyManagement,
                onNotifyChanged: cubit.setNotifyManagement,
              ),
              pinned: AppPinnedActions(
                primary: AppPrimaryButton(
                  label: LocaleKeys.securityNewIncidentSend.tr(),
                  icon: AppIcons.send,
                  isLoading: isBusy,
                  onPressed: () {
                    final place = cubit.placeController.text.trim();
                    if (place.isEmpty) {
                      context.showAppMessage(
                          LocaleKeys.securityBackendPlaceRequired.tr());
                      return;
                    }
                    send<SecurityReportedIncidentEntity>(
                      () => StaffCompound.run(
                        (compoundId) =>
                            serviceLocator<ReportSecurityIncident>()(
                          ReportSecurityIncidentParams(
                            compoundId: compoundId,
                            typeCode: SecurityIncidentTexts
                                .newIncidentTypes[form.typeIndex],
                            place: place,
                            description: cubit.detailsController.text,
                            photos: form.photos,
                            notifyManagement: form.notifyManagement,
                            latitude: cubit.location?.latitude,
                            longitude: cubit.location?.longitude,
                          ),
                        ),
                      ),
                      onSuccess: (reported) {
                        context.showAppMessage(
                          LocaleKeys.securityBackendIncidentReported
                              .tr(namedArgs: {
                            'id': ltrIsolate('${reported.incidentId}')
                          }),
                        );
                        context.pop(true);
                      },
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
