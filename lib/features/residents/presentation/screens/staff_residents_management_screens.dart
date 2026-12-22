import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/network/storage_files.dart'; //
import '../../../../core/result/result.dart'; //
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_photo_viewer_screen.dart'; //
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../domain/entities/resident_document_entity.dart'; //
import '../../domain/entities/residents_backend_entities.dart';
import '../../domain/entities/residents_permission_entity.dart';
import '../../domain/entities/residents_person_entity.dart';
import '../../domain/usecases/end_unit_lease.dart';
import '../../domain/usecases/get_resident_documents_use_case.dart'; //
import '../../domain/usecases/get_resident_profile.dart';
import '../../domain/usecases/get_unit_household.dart';
import '../../domain/usecases/lift_service_restriction.dart';
import '../../domain/usecases/restrict_unit_services.dart';
import '../../domain/usecases/set_member_permissions.dart';
import '../../helpers/residents_helpers.dart'; //
import '../backend/residents_backend.dart';
import '../residents_routes.dart';
import '../widgets/residents_permissions/residents_permissions_body.dart';
import '../widgets/residents_restrict/residents_restrict_body.dart';
import '../widgets/residents_shared/residents_record_body_widget.dart';
import '../widgets/residents_unit/residents_unit_body.dart';

ResultFuture<(ResidentProfileEntity, List<ResidentDocumentEntity>)> //
    _loadResidentRecord(int profileId) async { //
  final profile = await serviceLocator<GetResidentProfile>()(profileId); //
  final documents = //
      await serviceLocator<GetResidentDocumentsUseCase>()(profileId); //
  return profile.flatMap( //
      (value) => documents.map((rows) => (value, rows))); //
} //

void _openResidentDocument(BuildContext context, //
    List<ResidentDocumentEntity> documents, String documentId) { //
  final document = //
      documents.where((row) => '${row.id}' == documentId).firstOrNull; //
  final path = document?.storagePath; //
  if (path == null || path.isEmpty) { //
    context.showAppMessage(LocaleKeys.residentsBackendDocumentNoFile.tr()); //
    return; //
  } //
  openPhotoViewer(context, bucket: StorageFiles.idDocuments, paths: [path]); //
} //

class StaffResidentsUnitScreen extends StatelessWidget {
  const StaffResidentsUnitScreen({
    super.key,
    required this.unitId,
    this.unitRow,
  });

  final int unitId;
  final UnitRowEntity? unitRow;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.residentsUnitTitle.tr());
    return AppLoadView<List<UnitHouseholdRowEntity>>(
      load: () => serviceLocator<GetUnitHousehold>()(unitId),
      backRow: backRow,
      builder: (context, members, reload) {
        final ownerRow = members
            .where((m) => m.role?.startsWith('owner') ?? false)
            .firstOrNull;
        final tenantRow = members.where((m) => m.role == 'tenant').firstOrNull;
        final unitName = unitRow?.name ?? '#$unitId';
        final statusLabel = unitRow?.suspended != null
            ? LocaleKeys.residentsUnitsSuspended.tr()
            : ResidentsBackend.occupancyLabel(unitRow?.occupancy) ??
                LocaleKeys.residentsUnitsTitle.tr();
        final owner = ownerRow == null //
            ? null //
            : ResidentsPersonEntity(
                id: '${ownerRow.profileId}',
                letter: firstLetter(ownerRow.name),
                name: LocaleKeys.residentsUnitOwnerLine
                    .tr(namedArgs: {'name': ownerRow.name}),
                line: ResidentsBackend.roleLabel(ownerRow.role),
              );
        final tenant = tenantRow == null //
            ? null //
            : ResidentsPersonEntity(
                id: '${tenantRow.profileId}',
                letter: firstLetter(tenantRow.name),
                name: LocaleKeys.residentsUnitTenantLine
                    .tr(namedArgs: {'name': tenantRow.name}),
                line: ResidentsBackend.roleLabel(tenantRow.role),
              );
        return AppScaffold(
          backRow: backRow,
          body: ResidentsUnitBody(
            statusLabel: statusLabel,
            name: unitName,
            place: unitRow?.primaryResident ?? '',
            owner: owner,
            tenant: tenant,
            facts: [
              AppInfoLineData(
                icon: AppIcons.users,
                label: LocaleKeys.residentsUnitRegisteredResidents.tr(),
                value: getMembersCountText(members.length), //
              ),
            ],
            onOwnerPressed: ownerRow == null
                ? null
                : () => context.push(
                      ResidentsRoutes.owner('$unitId'),
                      extra: ownerRow.profileId,
                    ),
            onTenantPressed: tenantRow == null
                ? null
                : () => context.push(
                      ResidentsRoutes.tenant('$unitId'),
                      extra: tenantRow.profileId,
                    ),
          ),
          pinned: AppPinnedActions(
            primary: AppPrimaryButton(
              label: LocaleKeys.residentsUnitSuspend.tr(),
              icon: AppIcons.circlePause,
              onPressed: () async { //
                await context.push( //
                  ResidentsRoutes.suspend('$unitId'), //
                  extra: unitRow, //
                ); //
                reload(); //
              }, //
            ),
          ),
        );
      },
    );
  }
}

class StaffResidentsPermissionsScreen extends StatefulWidget {
  const StaffResidentsPermissionsScreen({
    super.key,
    required this.profileId,
    this.initialProfile,
  });

  final int profileId;
  final ResidentProfileEntity? initialProfile;

  @override
  State<StaffResidentsPermissionsScreen> createState() =>
      _StaffResidentsPermissionsScreenState();
}

class _StaffResidentsPermissionsScreenState
    extends State<StaffResidentsPermissionsScreen> {
  bool? _visitorPasses;
  bool? _familyMembers;
  bool? _facilityBooking;
  bool? _registerCars;

  void _initFrom(ResidentPermissionsEntity perms) {
    _visitorPasses ??= perms.visitorPasses;
    _familyMembers ??= perms.familyMembers;
    _facilityBooking ??= perms.facilityBooking;
    _registerCars ??= perms.registerCars;
  }

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsPermissionsTitle.tr());
    return AppLoadView<ResidentProfileEntity>(
      load: () => serviceLocator<GetResidentProfile>()(widget.profileId),
      backRow: backRow,
      builder: (context, profile, reload) {
        final membership = profile.primaryMembership;
        if (membership == null) {
          return AppScaffold(
            backRow: backRow,
            body: AppStatusBody.message(
              icon: AppIcons.shield,
              title: LocaleKeys.residentsRegistrationNone.tr(),
              line: '',
            ),
          );
        }
        _initFrom(membership.permissions);
        final name = profile.displayName(context.locale.languageCode);
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: ResidentsPermissionsBody(
              letter: firstLetter(name),
              name: name,
              line: membership.unitName,
              permissions: [
                ResidentsPermissionEntity(
                  title: LocaleKeys.residentsPermissionsIssuePasses.tr(),
                  line: LocaleKeys.residentsPermissionsIssuePassesLine.tr(),
                  isAllowed: _visitorPasses!,
                ),
                ResidentsPermissionEntity(
                  title: LocaleKeys.residentsRestrictAddFamily.tr(),
                  line: LocaleKeys.residentsPermissionsAddFamilyLine.tr(),
                  isAllowed: _familyMembers!,
                ),
                ResidentsPermissionEntity(
                  title: LocaleKeys.residentsRestrictFacilityBooking.tr(),
                  line: LocaleKeys.residentsPermissionsBookingLine.tr(),
                  isAllowed: _facilityBooking!,
                ),
                ResidentsPermissionEntity(
                  title: LocaleKeys.residentsRestrictRegisterCars.tr(),
                  line: LocaleKeys.residentsPermissionsCarsLine.tr(),
                  isAllowed: _registerCars!,
                ),
              ],
              onPermissionChanged: (index, value) {
                switch (index) {
                  case 0:
                    _visitorPasses = value;
                  case 1:
                    _familyMembers = value;
                  case 2:
                    _facilityBooking = value;
                  case 3:
                    _registerCars = value;
                }
              },
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.residentsPermissionsHint
                  .tr(namedArgs: {'name': name}),
              primary: AppPrimaryButton(
                label: LocaleKeys.residentsPermissionsSave.tr(),
                icon: AppIcons.check,
                isLoading: isBusy,
                onPressed: () => send(
                  () => serviceLocator<SetMemberPermissions>()(
                    SetMemberPermissionsParams(
                      membershipId: membership.membershipId,
                      visitorPasses: _visitorPasses!,
                      familyMembers: _familyMembers!,
                      facilityBooking: _facilityBooking!,
                      registerCars: _registerCars!,
                    ),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.residentsBackendPermissionsSaved.tr());
                    context.pop();
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class StaffResidentsRestrictScreen extends StatefulWidget {
  const StaffResidentsRestrictScreen({
    super.key,
    required this.profileId,
    this.unitId,
  });

  final int profileId;
  final int? unitId;

  @override
  State<StaffResidentsRestrictScreen> createState() =>
      _StaffResidentsRestrictScreenState();
}

class _StaffResidentsRestrictScreenState
    extends State<StaffResidentsRestrictScreen> {
  static const List<String> _reasonCodes = ['unpaid_dues', 'violation'];
  static const List<String> _serviceCodes = [
    'visitor_passes',
    'facility_booking',
    'family_members',
    'register_cars',
  ];

  int _reasonIndex = 0;
  Set<int> _selectedServices = {0, 1};

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsResidentRestrict.tr());
    return AppLoadView<ResidentProfileEntity>(
      load: () => serviceLocator<GetResidentProfile>()(widget.profileId),
      backRow: backRow,
      builder: (context, profile, reload) {
        final name = profile.displayName(context.locale.languageCode);
        final membership = profile.primaryMembership;
        final targetUnitId = widget.unitId ?? membership?.unitId;
        final existingRestriction = membership?.restrictions.firstOrNull;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: ResidentsRestrictBody(
              letter: firstLetter(name),
              name: name,
              line: membership?.unitName ?? '',
              reasons: [
                AppChoiceData(
                  icon: AppIcons.wallet,
                  title: LocaleKeys.residentsRestrictUnpaid.tr(),
                  line: LocaleKeys.residentsRestrictUnpaidLine.tr(),
                ),
                AppChoiceData(
                  icon: AppIcons.triangleAlert,
                  title: LocaleKeys.residentsRestrictViolation.tr(),
                  line: LocaleKeys.residentsRestrictViolationLine.tr(),
                ),
              ],
              services: [
                LocaleKeys.residentsRestrictVisitorPasses.tr(),
                LocaleKeys.residentsRestrictFacilityBooking.tr(),
                LocaleKeys.residentsRestrictAddFamily.tr(),
                LocaleKeys.residentsRestrictRegisterCars.tr(),
              ],
              initialServices: _selectedServices,
              onReasonSelected: (index) => _reasonIndex = index,
              onServicesChanged: (indices) => _selectedServices = indices,
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.residentsRestrictHint.tr(),
              secondary: existingRestriction == null
                  ? null
                  : AppSecondaryButton(
                      label: LocaleKeys.residentsBackendLiftRestriction.tr(),
                      icon: AppIcons.check,
                      onPressed: isBusy
                          ? null
                          : () => send(
                                () => serviceLocator<LiftServiceRestriction>()(
                                    existingRestriction.id),
                                onSuccess: (_) {
                                  context.showAppMessage(LocaleKeys
                                      .residentsBackendRestrictionLifted
                                      .tr());
                                  context.pop();
                                },
                              ),
                    ),
              primary: AppPrimaryButton(
                label: LocaleKeys.residentsResidentRestrict.tr(),
                icon: AppIcons.circlePause,
                isLoading: isBusy,
                onPressed: targetUnitId == null || _selectedServices.isEmpty
                    ? null
                    : () => send(
                          () => serviceLocator<RestrictUnitServices>()(
                            RestrictUnitServicesParams(
                              unitId: targetUnitId,
                              reason: _reasonCodes[_reasonIndex],
                              services: [
                                for (final index in _selectedServices)
                                  _serviceCodes[index],
                              ],
                              note: null,
                            ),
                          ),
                          onSuccess: (_) {
                            context.showAppMessage(LocaleKeys
                                .residentsBackendServicesRestricted
                                .tr());
                            context.pop();
                          },
                        ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class StaffResidentsOwnerRecordScreen extends StatelessWidget {
  const StaffResidentsOwnerRecordScreen({super.key, required this.profileId});

  final int profileId;

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsRecordOwnerTitle.tr());
    return AppLoadView<(ResidentProfileEntity, List<ResidentDocumentEntity>)>( //
      load: () => _loadResidentRecord(profileId), //
      backRow: backRow,
      builder: (context, data, reload) { //
        final (profile, documents) = data; //
        final name = profile.displayName(context.locale.languageCode);
        final membership = profile.memberships //
                .where((m) => m.role?.startsWith('owner') ?? false) //
                .firstOrNull ?? //
            profile.primaryMembership; //
        return AppScaffold(
          backRow: backRow,
          body: ResidentsRecordBodyWidget(
            letter: firstLetter(name),
            name: name,
            line: membership?.unitName ?? '',
            facts: [
              if (profile.maskedNationalId case final id?)
                AppInfoLineData(
                  icon: AppIcons.idCard,
                  label: LocaleKeys.residentsRegistrationNationalId.tr(),
                  value: ltrIsolate(id),
                ),
              if (profile.phone case final phone?)
                AppInfoLineData(
                  icon: AppIcons.phone,
                  label: LocaleKeys.residentsRegistrationPhone.tr(),
                  value: formatPhone(phone),
                ),
              if (membership?.startsOn case final startsOn?)
                AppInfoLineData(
                  icon: AppIcons.calendar,
                  label: LocaleKeys.residentsRecordHandoverDate.tr(),
                  value: ltrIsolate(startsOn),
                ),
            ],
            documents: getResidentsDocumentEntities( //
                documents, context.locale.languageCode), //
            onDocumentPressed: (document) => _openResidentDocument( //
                context, documents, document.id), //
          ),
        );
      },
    );
  }
}

class StaffResidentsTenantRecordScreen extends StatelessWidget {
  const StaffResidentsTenantRecordScreen({super.key, required this.profileId});

  final int profileId;

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsRecordTenantTitle.tr());
    return AppLoadView<(ResidentProfileEntity, List<ResidentDocumentEntity>)>( //
      load: () => _loadResidentRecord(profileId), //
      backRow: backRow,
      builder: (context, data, reload) { //
        final (profile, documents) = data; //
        final name = profile.displayName(context.locale.languageCode);
        final membership =
            profile.memberships.where((m) => m.role == 'tenant').firstOrNull ??
                profile.primaryMembership;
        final leaseRange = [membership?.startsOn, membership?.endsOn]
            .whereType<String>()
            .where((part) => part.isNotEmpty)
            .join(' - ');
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: ResidentsRecordBodyWidget(
              letter: firstLetter(name),
              name: name,
              line: membership?.unitName ?? '',
              facts: [
                if (profile.maskedNationalId case final id?)
                  AppInfoLineData(
                    icon: AppIcons.idCard,
                    label: LocaleKeys.residentsRegistrationNationalId.tr(),
                    value: ltrIsolate(id),
                  ),
                if (profile.phone case final phone?)
                  AppInfoLineData(
                    icon: AppIcons.phone,
                    label: LocaleKeys.residentsRegistrationPhone.tr(),
                    value: formatPhone(phone),
                  ),
                if (leaseRange.isNotEmpty)
                  AppInfoLineData(
                    icon: AppIcons.calendar,
                    label: LocaleKeys.residentsRecordLeasePeriod.tr(),
                    value: ltrIsolate(leaseRange),
                  ),
                AppInfoLineData(
                  icon: AppIcons.users,
                  label: LocaleKeys.residentsRecordFamilyMembers.tr(),
                  value: getMembersCountText(profile.totalHouseholdCount), //
                ),
              ],
              documents: getResidentsDocumentEntities( //
                  documents, context.locale.languageCode), //
              onDocumentPressed: (document) => _openResidentDocument( //
                  context, documents, document.id), //
            ),
            pinned: membership == null
                ? null
                : AppPinnedActions(
                    explanation: LocaleKeys.residentsRecordTenantHint.tr(),
                    primary: AppPrimaryButton(
                      label: LocaleKeys.residentsRecordEndLease.tr(),
                      icon: AppIcons.logOut,
                      isLoading: isBusy,
                      onPressed: () {
                        final today =
                            DateTime.now().toIso8601String().substring(0, 10);
                        send(
                          () => serviceLocator<EndUnitLease>()(
                            EndUnitLeaseParams(
                              membershipId: membership.membershipId,
                              endsOn: today,
                              ownerMovesIn: false,
                            ),
                          ),
                          onSuccess: (_) {
                            context.showAppMessage(
                                LocaleKeys.residentsBackendLeaseEnded.tr());
                            context.pop();
                          },
                        );
                      },
                    ),
                  ),
          ),
        );
      },
    );
  }
}
