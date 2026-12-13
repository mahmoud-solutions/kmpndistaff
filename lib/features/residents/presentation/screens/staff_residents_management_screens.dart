import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/residents_backend_entities.dart';
import '../../domain/entities/residents_permission_entity.dart';
import '../../domain/entities/residents_person_entity.dart';
import '../../domain/usecases/end_unit_lease.dart';
import '../../domain/usecases/get_resident_profile.dart';
import '../../domain/usecases/get_unit_household.dart';
import '../../domain/usecases/lift_service_restriction.dart';
import '../../domain/usecases/lift_unit_suspension.dart';
import '../../domain/usecases/restrict_unit_services.dart';
import '../../domain/usecases/search_compound_residents.dart';
import '../../domain/usecases/set_member_permissions.dart';
import '../../domain/usecases/suspend_unit.dart';
import '../backend/residents_backend.dart';
import '../residents_routes.dart';
import '../widgets/residents_list/residents_list_body.dart';
import '../widgets/residents_permissions/residents_permissions_body.dart';
import '../widgets/residents_restrict/residents_restrict_body.dart';
import '../widgets/residents_shared/residents_record_body_widget.dart';
import '../widgets/residents_suspend/residents_suspend_body.dart';
import '../widgets/residents_unit/residents_unit_body.dart';

class StaffResidentsListScreen extends StatefulWidget {
  const StaffResidentsListScreen({super.key});

  @override
  State<StaffResidentsListScreen> createState() =>
      _StaffResidentsListScreenState();
}

class _StaffResidentsListScreenState extends State<StaffResidentsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int _filterIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesFilter(ResidentSearchRowEntity row) => switch (_filterIndex) {
        1 => row.role == 'owner',
        2 => row.role == 'tenant',
        3 => row.role == 'company',
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    return AppLoadView<List<ResidentSearchRowEntity>>(
      key: ValueKey(_query),
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<SearchCompoundResidents>()(
          SearchCompoundResidentsParams(compoundId: compoundId, query: _query),
        ),
      ),
      hasTabBar: true,
      builder: (context, rows, reload) {
        final filtered = rows.where(_matchesFilter).toList();
        return AppScaffold(
          hasTabBar: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResidentsListBody(
                filters: [
                  LocaleKeys.commonAll.tr(),
                  LocaleKeys.residentsListOwners.tr(),
                  LocaleKeys.residentsListTenants.tr(),
                  LocaleKeys.residentsListCompanies.tr(),
                ],
                searchController: _searchController,
                onSearchChanged: (value) => setState(() => _query = value),
                initialFilterIndex: _filterIndex,
                onFilterSelected: (index) =>
                    setState(() => _filterIndex = index),
                residents: [
                  for (final row in filtered)
                    ResidentsPersonEntity(
                      id: '${row.profileId}',
                      letter: firstLetter(row.displayName(lang)),
                      name: row.displayName(lang),
                      line: [row.unitName, row.role]
                          .whereType<String>()
                          .where((part) => part.isNotEmpty)
                          .join('، '),
                    ),
                ],
                onResidentPressed: (person) =>
                    context.push(ResidentsRoutes.resident(person.id)),
              ),
              if (filtered.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.users,
                  title: LocaleKeys.residentsBackendNoResidents.tr(),
                  line: '',
                ),
            ],
          ),
        );
      },
    );
  }
}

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
        final owner = ownerRow == null
            ? ResidentsPersonEntity(
                id: '0',
                letter: '#',
                name: LocaleKeys.residentsRegistrationNone.tr(),
                line: '',
              )
            : ResidentsPersonEntity(
                id: '${ownerRow.profileId}',
                letter: firstLetter(ownerRow.name),
                name: LocaleKeys.residentsUnitOwnerLine
                    .tr(namedArgs: {'name': ownerRow.name}),
                line: ResidentsBackend.roleLabel(ownerRow.role),
              );
        final tenant = tenantRow == null
            ? ResidentsPersonEntity(
                id: '0',
                letter: '#',
                name: LocaleKeys.residentsRegistrationNone.tr(),
                line: '',
              )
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
                value: LocaleKeys.residentsBackendProfileMembersCount
                    .tr(namedArgs: {'count': ltrIsolate('${members.length}')}),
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
              onPressed: () => context.push(
                ResidentsRoutes.suspend('$unitId'),
                extra: unitRow,
              ),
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

class StaffResidentsSuspendScreen extends StatefulWidget {
  const StaffResidentsSuspendScreen({
    super.key,
    required this.unitId,
    this.unitRow,
    this.activeSuspensionId,
  });

  final int unitId;
  final UnitRowEntity? unitRow;
  final String? activeSuspensionId;

  @override
  State<StaffResidentsSuspendScreen> createState() =>
      _StaffResidentsSuspendScreenState();
}

class _StaffResidentsSuspendScreenState
    extends State<StaffResidentsSuspendScreen> {
  static const List<String> _kinds = [
    'finishing_works',
    'legal_dispute',
    'unsold',
  ];

  late final TextEditingController _fromController = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  final TextEditingController _toController = TextEditingController();
  int _kindIndex = 0;

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeSuspensionId = widget.activeSuspensionId;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsUnitSuspend.tr()),
        body: ResidentsSuspendBody(
          unitName: widget.unitRow?.name ?? '#${widget.unitId}',
          unitLine: widget.unitRow?.primaryResident ?? '',
          reasons: [
            AppChoiceData(
              icon: AppIcons.paintRoller,
              title: LocaleKeys.residentsSuspendFinishing.tr(),
              line: LocaleKeys.residentsSuspendFinishingLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.scale,
              title: LocaleKeys.residentsSuspendDispute.tr(),
              line: LocaleKeys.residentsSuspendDisputeLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.building2,
              title: LocaleKeys.residentsSuspendUnsold.tr(),
              line: LocaleKeys.residentsSuspendUnsoldLine.tr(),
            ),
          ],
          fromDate: _fromController.text,
          toDate: _toController.text,
          onReasonSelected: (index) => _kindIndex = index,
          fromController: _fromController,
          toController: _toController,
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.residentsSuspendHint.tr(),
          secondary: activeSuspensionId == null
              ? null
              : AppSecondaryButton(
                  label: LocaleKeys.residentsBackendLiftSuspension.tr(),
                  icon: AppIcons.check,
                  onPressed: isBusy
                      ? null
                      : () => send(
                            () => serviceLocator<LiftUnitSuspension>()(
                                activeSuspensionId),
                            onSuccess: (_) {
                              context.showAppMessage(LocaleKeys
                                  .residentsBackendSuspensionLifted
                                  .tr());
                              context.pop();
                            },
                          ),
                ),
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsUnitSuspend.tr(),
            icon: AppIcons.circlePause,
            isLoading: isBusy,
            onPressed: () => send(
              () => serviceLocator<SuspendUnit>()(
                SuspendUnitParams(
                  unitId: widget.unitId,
                  kind: _kinds[_kindIndex],
                  startsOn: _fromController.text.trim(),
                  endsOn: _toController.text.trim().isEmpty
                      ? null
                      : _toController.text.trim(),
                ),
              ),
              onSuccess: (_) {
                context.showAppMessage(
                    LocaleKeys.residentsBackendUnitSuspended.tr());
                context.pop();
              },
            ),
          ),
        ),
      ),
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
    return AppLoadView<ResidentProfileEntity>(
      load: () => serviceLocator<GetResidentProfile>()(profileId),
      backRow: backRow,
      builder: (context, profile, reload) {
        final name = profile.displayName(context.locale.languageCode);
        final membership =
            profile.memberships.where((m) => m.role == 'owner').firstOrNull ??
                profile.primaryMembership;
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
            documents: const [],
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
    return AppLoadView<ResidentProfileEntity>(
      load: () => serviceLocator<GetResidentProfile>()(profileId),
      backRow: backRow,
      builder: (context, profile, reload) {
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
                  value: LocaleKeys.residentsBackendProfileMembersCount.tr(
                      namedArgs: {
                        'count': ltrIsolate('${profile.totalHouseholdCount}')
                      }),
                ),
              ],
              documents: const [],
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
