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
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_reply_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_small_pill_button.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../../core/widgets/app_text_link.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/residents_backend_entities.dart';
import '../../domain/entities/residents_chat_message_entity.dart';
import '../../domain/entities/residents_complaint_entity.dart';
import '../../domain/entities/residents_inbox_item_entity.dart';
import '../../domain/entities/residents_inbox_kind.dart';
import '../../domain/entities/residents_unit_entity.dart';
import '../../domain/usecases/approve_registration.dart';
import '../../domain/usecases/approve_tenant_request.dart';
import '../../domain/usecases/ask_owner_for_lease.dart';
import '../../domain/usecases/close_complaint.dart';
import '../../domain/usecases/decide_household_member.dart';
import '../../domain/usecases/decide_listing.dart';
import '../../domain/usecases/get_complaint_messages.dart';
import '../../domain/usecases/get_complaints.dart';
import '../../domain/usecases/get_registration_review.dart';
import '../../domain/usecases/get_units.dart';
import '../../domain/usecases/post_complaint_message.dart';
import '../../domain/usecases/reject_registration.dart';
import '../backend/residents_backend.dart';
import '../residents_routes.dart';
import '../widgets/residents_ad/residents_ad_body.dart';
import '../widgets/residents_complaint/residents_complaint_body.dart';
import '../widgets/residents_complaints/residents_complaints_body.dart';
import '../widgets/residents_id_review/residents_id_review_body.dart';
import '../widgets/residents_inbox/residents_inbox_body.dart';
import '../widgets/residents_reject/residents_reject_body.dart';
import '../widgets/residents_shared/residents_record_body_widget.dart';
import '../widgets/residents_units/residents_units_body.dart';

/// «الوارد» with a backend (`residents_inbox`, open complaints count).
class StaffResidentsInboxScreen extends StatelessWidget {
  const StaffResidentsInboxScreen({super.key});

  static ResultFuture<(List<ResidentsInboxRowEntity>, int)> _load() async {
    final inbox = await ResidentsBackend.loadInbox();
    final complaints = await StaffCompound.run(
      (compoundId) => serviceLocator<GetComplaints>()(
        GetComplaintsParams(compoundId: compoundId, status: 'open'),
      ),
    );
    return inbox.map(
      (rows) => (
        rows
            .where((row) => ResidentsBackend.shownInboxKinds.contains(row.kind))
            .toList(),
        complaints.getOrElse((_) => const []).length,
      ),
    );
  }

  Future<void> _open(
    BuildContext context,
    ResidentsInboxItemEntity item,
    List<ResidentsInboxRowEntity> rows,
    VoidCallback reload,
  ) async {
    final row = rows.where((r) => r.id == item.id).firstOrNull;
    if (row?.kind == 'household_member') {
      final isApproved = await showAppConfirmSheet(
        context,
        icon: AppIcons.userPlus,
        title: item.title,
        message: item.line,
        confirmLabel: LocaleKeys.residentsTenantRequestApprove.tr(),
        confirmIcon: AppIcons.check,
        cancelLabel: LocaleKeys.residentsIdReviewReject.tr(),
      );
      if (!context.mounted) return;
      final result = await serviceLocator<DecideHouseholdMember>()(
        DecideHouseholdMemberParams(
          invitationId: row!.id,
          approve: isApproved,
          reason: null,
        ),
      );
      if (!context.mounted) return;
      result.match(
        context.showFailureMessage,
        (_) {
          context.showAppMessage(isApproved
              ? LocaleKeys.residentsBackendHouseholdApproved.tr()
              : LocaleKeys.residentsBackendHouseholdRejected.tr());
          reload();
        },
      );
      return;
    }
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
    return AppLoadView<(List<ResidentsInboxRowEntity>, int)>(
      load: _load,
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, data, reload) {
        final (rows, openComplaints) = data;
        return AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResidentsInboxBody(
                staffName: StaffCompound.nameOr(
                  LocaleKeys.rolesResidentsTitle.tr(),
                  languageCode: context.locale.languageCode,
                ),
                roleLine: LocaleKeys.commonRoleLine.tr(namedArgs: {
                  'role': LocaleKeys.rolesResidentsTitle.tr(),
                  'post': LocaleKeys.rolesResidentsPost.tr(),
                }),
                toReviewCount: rows.length,
                openComplaintsCount: openComplaints,
                items: [for (final row in rows) ResidentsBackend.itemOf(row)],
                onOpenComplaintsPressed: () =>
                    context.go(ResidentsRoutes.complaints),
                onItemPressed: (item) => _open(context, item, rows, reload),
              ),
              if (rows.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.inbox,
                  title: LocaleKeys.residentsBackendNothingToReview.tr(),
                  line: LocaleKeys.residentsBackendNothingToReviewLine.tr(),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// A registration with a backend: the review data
/// (`registration_review_data`), «تفعيل» (`approve_registration_id`) and
/// «رفض» (the reasons screen).
class StaffResidentsIdReviewScreen extends StatelessWidget {
  const StaffResidentsIdReviewScreen({super.key, required this.registrationId});

  final String registrationId;

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsRegistrationReviewCard.tr());
    return AppLoadView<RegistrationReviewEntity>(
      load: () => serviceLocator<GetRegistrationReview>()(registrationId),
      backRow: backRow,
      builder: (context, review, reload) => AppBackendAction(
        builder: (context, isBusy, send) => AppScaffold(
          backRow: AppBackRow(
            title: LocaleKeys.residentsRegistrationReviewCard.tr(),
            trailingAction: review.profileId == null
                ? null
                : AppSmallPillButton(
                    label: LocaleKeys.residentsBackendProfileOpenProfile.tr(),
                    icon: AppIcons.user,
                    isFilled: false,
                    onPressed: () => context
                        .push(ResidentsRoutes.resident('${review.profileId}')),
                  ),
          ),
          body: ResidentsIdReviewBody(
            sides: const [],
            facts: [
              if (review.name case final name?)
                AppInfoLineData(
                    icon: AppIcons.user,
                    label: LocaleKeys.residentsBackendKindRegistration.tr(),
                    value: name),
              if (review.maskedNationalId case final id?)
                AppInfoLineData(
                    icon: AppIcons.idCard,
                    label: LocaleKeys.residentsRegistrationNationalId.tr(),
                    value: ltrIsolate(id)),
              if (review.phone case final phone?)
                AppInfoLineData(
                    icon: AppIcons.phone,
                    label: LocaleKeys.residentsRegistrationPhone.tr(),
                    value: formatPhone(phone)),
              if (review.developerMatch case final match?)
                AppInfoLineData(
                    icon: AppIcons.shieldCheck,
                    label: LocaleKeys.residentsBackendMatch.tr(),
                    value: switch (match) {
                      'matched' => LocaleKeys.residentsBackendMatchMatched.tr(),
                      'not_matched' =>
                        LocaleKeys.residentsBackendMatchNotMatched.tr(),
                      _ => LocaleKeys.residentsBackendMatchNoRecord.tr(),
                    }),
              if (review.otherProfilesCount > 0)
                AppInfoLineData(
                    icon: AppIcons.users,
                    label: LocaleKeys.residentsRegistrationOtherAccount.tr(),
                    value: LocaleKeys.residentsBackendOtherAccounts.tr(
                        namedArgs: {
                          'count': ltrIsolate('${review.otherProfilesCount}')
                        })),
            ],
          ),
          pinned: AppPinnedActions(
            explanation: LocaleKeys.residentsIdReviewHint.tr(),
            secondary: AppSecondaryButton(
              label: LocaleKeys.residentsIdReviewReject.tr(),
              icon: AppIcons.x,
              onPressed: () => context
                  .push(ResidentsRoutes.reject(registrationId), extra: review),
            ),
            primary: AppPrimaryButton(
              label: LocaleKeys.residentsIdReviewActivate.tr(),
              icon: AppIcons.userCheck,
              isLoading: isBusy,
              onPressed: () => send(
                () => serviceLocator<ApproveRegistration>()(
                  ApproveRegistrationParams(
                    registrationId: registrationId,
                    version: review.version,
                  ),
                ),
                onSuccess: (_) {
                  context.showAppMessage(
                      LocaleKeys.residentsBackendActivated.tr());
                  context.go(ResidentsRoutes.inbox);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rejecting a registration with a backend (`reject_registration`).
class StaffResidentsRejectScreen extends StatefulWidget {
  const StaffResidentsRejectScreen({super.key, required this.review});

  final RegistrationReviewEntity review;

  @override
  State<StaffResidentsRejectScreen> createState() =>
      _StaffResidentsRejectScreenState();
}

class _StaffResidentsRejectScreenState
    extends State<StaffResidentsRejectScreen> {
  static const List<String> _reasonCodes = ['blurry', 'expired', 'mismatch'];
  late final TextEditingController _messageController =
      TextEditingController(text: LocaleKeys.residentsRejectBlurryMessage.tr());
  int _reasonIndex = 0;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsIdReviewReject.tr()),
        body: ResidentsRejectBody(
          reasons: [
            AppChoiceData(
              icon: AppIcons.imageOff,
              title: LocaleKeys.residentsRejectBlurry.tr(),
              line: LocaleKeys.residentsRejectBlurryLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.calendarX,
              title: LocaleKeys.residentsRejectExpired.tr(),
              line: LocaleKeys.residentsRejectExpiredLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.userX,
              title: LocaleKeys.residentsRejectMismatch.tr(),
              line: LocaleKeys.residentsRejectMismatchLine.tr(),
            ),
          ],
          initialMessage: _messageController.text,
          messageController: _messageController,
          onReasonChanged: (index) => _reasonIndex = index,
        ),
        pinned: AppPinnedActions(
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsRejectSend.tr(),
            icon: AppIcons.send,
            isLoading: isBusy,
            onPressed: () => send(
              () => serviceLocator<RejectRegistration>()(
                RejectRegistrationParams(
                  registrationId: widget.review.id,
                  reasonCode: _reasonCodes[_reasonIndex],
                  message: _messageController.text,
                  version: widget.review.version,
                ),
              ),
              onSuccess: (_) {
                context
                    .showAppMessage(LocaleKeys.residentsBackendRejected.tr());
                context.go(ResidentsRoutes.inbox);
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A tenant request with a backend: approve (`approve_tenant_request`) or
/// ask the owner for the lease (`ask_owner_for_lease`).
class StaffResidentsTenantRequestScreen extends StatelessWidget {
  const StaffResidentsTenantRequestScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    final backRow =
        AppBackRow(title: LocaleKeys.residentsTenantRequestTitle.tr());
    return AppLoadView<ResidentsInboxRowEntity>(
      load: () => ResidentsBackend.loadInboxRow(requestId),
      backRow: backRow,
      builder: (context, row, reload) {
        final name = row.title ?? LocaleKeys.residentsBackendKindTenant.tr();
        final version = row.version ?? 0;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: ResidentsRecordBodyWidget(
              letter: firstLetter(name),
              name: name,
              line: row.line ?? '',
              facts: const [],
              documents: const [],
            ),
            pinned: AppPinnedActions(
              secondary: AppSecondaryButton(
                label: LocaleKeys.residentsTenantRequestRequestLease.tr(),
                icon: AppIcons.fileText,
                onPressed: () => send(
                  () => serviceLocator<AskOwnerForLease>()(
                    AskOwnerForLeaseParams(
                        requestId: requestId, version: version),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.residentsBackendLeaseRequested.tr());
                    context.pop();
                  },
                ),
              ),
              primary: AppPrimaryButton(
                label: LocaleKeys.residentsTenantRequestApprove.tr(),
                icon: AppIcons.check,
                isLoading: isBusy,
                onPressed: () => send(
                  () => serviceLocator<ApproveTenantRequest>()(
                    ApproveTenantRequestParams(
                        requestId: requestId, version: version),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.residentsBackendTenantApproved.tr());
                    context.go(ResidentsRoutes.inbox);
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

/// A classified listing with a backend: publish or reject
/// (`decide_listing`).
class StaffResidentsAdScreen extends StatelessWidget {
  const StaffResidentsAdScreen({super.key, required this.adId});

  final String adId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.residentsAdTitle.tr());
    return AppLoadView<ResidentsInboxRowEntity>(
      load: () => ResidentsBackend.loadInboxRow(adId),
      backRow: backRow,
      builder: (context, row, reload) => AppBackendAction(
        builder: (context, isBusy, send) {
          void decide(bool publish) => send(
                () => serviceLocator<DecideListing>()(DecideListingParams(
                  listingId: adId,
                  publish: publish,
                  reason: publish
                      ? null
                      : LocaleKeys.residentsBackendAdRejectReason.tr(),
                )),
                onSuccess: (_) {
                  context.showAppMessage(publish
                      ? LocaleKeys.residentsBackendAdPublished.tr()
                      : LocaleKeys.residentsBackendAdRejected.tr());
                  context.go(ResidentsRoutes.inbox);
                },
              );
          return AppScaffold(
            backRow: backRow,
            body: ResidentsAdBody(
              title: row.title ?? LocaleKeys.residentsBackendKindListing.tr(),
              description: row.summary['description']?.toString() ?? '',
              facts: [
                if (row.line case final line?)
                  AppInfoLineData(
                    icon: AppIcons.banknote,
                    label: LocaleKeys.residentsAdPrice.tr(),
                    value: line,
                  ),
              ],
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.residentsAdHint.tr(),
              secondary: AppSecondaryButton(
                label: LocaleKeys.residentsAdRejectWithReason.tr(),
                icon: AppIcons.x,
                onPressed: () => decide(false),
              ),
              primary: AppPrimaryButton(
                label: LocaleKeys.residentsAdPublish.tr(),
                icon: AppIcons.check,
                isLoading: isBusy,
                onPressed: () => decide(true),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// «الشكاوى» with a backend: open or closed (`complaints_list`).
class StaffResidentsComplaintsScreen extends StatelessWidget {
  const StaffResidentsComplaintsScreen({super.key});

  static const List<String> _statuses = ['open', 'closed'];

  static ResultFuture<Map<String, List<ComplaintRowEntity>>> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final status in _statuses)
            serviceLocator<GetComplaints>()(
              GetComplaintsParams(compoundId: compoundId, status: status),
            ),
        ]);
        final lists = <String, List<ComplaintRowEntity>>{};
        for (var i = 0; i < results.length; i++) {
          final failure = results[i].getLeft().toNullable();
          if (failure != null) return Left(failure);
          lists[_statuses[i]] = results[i].getOrElse((_) => const []);
        }
        return Right(lists);
      });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<Map<String, List<ComplaintRowEntity>>>(
      load: _loadAll,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final complaints =
                lists[_statuses[filterIndex]] ?? const <ComplaintRowEntity>[];
            String labelOf(String text, String status) =>
                '$text ${ltrIsolate('${(lists[status] ?? const []).length}')}';
            return AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ResidentsComplaintsBody(
                    filters: [
                      labelOf(LocaleKeys.residentsComplaintsOpen.tr(), 'open'),
                      labelOf(
                          LocaleKeys.residentsComplaintsClosed.tr(), 'closed'),
                    ],
                    initialFilterIndex: filterIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    complaints: [
                      for (final complaint in complaints)
                        ResidentsComplaintEntity(
                          id: complaint.id,
                          icon: AppIcons.messageSquare,
                          title: complaint.subject,
                          from: LocaleKeys.residentsComplaintsFrom
                              .tr(namedArgs: {
                            'name': [
                              complaint.complainantName,
                              complaint.unitName
                            ].whereType<String>().join('، '),
                          }),
                          time: complaint.lastMessageAt == null
                              ? ''
                              : clockOf(complaint.lastMessageAt!),
                        ),
                    ],
                    onComplaintPressed: (complaint) async {
                      await context.push(
                        ResidentsRoutes.complaint(complaint.id),
                        extra: complaints
                            .firstWhere((row) => row.id == complaint.id),
                      );
                      await reload();
                    },
                  ),
                  if (complaints.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.messageSquare,
                      title: LocaleKeys.residentsBackendNoComplaints.tr(),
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

/// One complaint with a backend: the thread (`complaint_messages`), the
/// reply bar (`post_complaint_message`) and closing (`close_complaint`).
class StaffResidentsComplaintScreen extends StatelessWidget {
  const StaffResidentsComplaintScreen({super.key, required this.complaint});

  final ComplaintRowEntity complaint;

  @override
  Widget build(BuildContext context) {
    final profileId = complaint.complainantProfileId;
    final backRow = AppBackRow(
      title: LocaleKeys.residentsComplaintTitle.tr(),
      trailingAction: profileId == null
          ? null
          : AppSmallPillButton(
              label: LocaleKeys.residentsBackendProfileOpenProfile.tr(),
              icon: AppIcons.user,
              isFilled: false,
              onPressed: () =>
                  context.push(ResidentsRoutes.resident('$profileId')),
            ),
    );
    return AppLoadView<List<ComplaintMessageEntity>>(
      load: () => serviceLocator<GetComplaintMessages>()(complaint.id),
      backRow: backRow,
      refreshEvery: const Duration(seconds: 15),
      builder: (context, messages, reload) => AppBackendAction(
        builder: (context, isBusy, send) => AppScaffold(
          backRow: backRow,
          body: ResidentsComplaintBody(
            statusIcon: AppIcons.messageSquare,
            statusLabel: complaint.isOpen
                ? LocaleKeys.residentsComplaintsOpen.tr()
                : LocaleKeys.residentsComplaintsClosed.tr(),
            title: complaint.subject,
            from: LocaleKeys.residentsComplaintsFrom.tr(namedArgs: {
              'name': [complaint.complainantName, complaint.unitName]
                  .whereType<String>()
                  .join('، '),
            }),
            messages: [
              for (final message in messages)
                ResidentsChatMessageEntity(
                  text: message.body,
                  time: message.createdAt == null
                      ? ''
                      : clockOf(message.createdAt!),
                  isFromStaff: message.isFromStaff,
                ),
            ],
          ),
          pinned: complaint.isOpen
              ? AppPinnedActions(
                  secondary: Center(
                    child: AppTextLink(
                      label: LocaleKeys.residentsComplaintCloseWithMessage.tr(),
                      onPressed: () => send(
                        () => serviceLocator<CloseComplaint>()(
                          CloseComplaintParams(
                            complaintId: complaint.id,
                            closingMessage:
                                LocaleKeys.residentsBackendClosingMessage.tr(),
                          ),
                        ),
                        onSuccess: (_) {
                          context.showAppMessage(
                              LocaleKeys.residentsBackendComplaintClosed.tr());
                          context.pop();
                        },
                      ),
                    ),
                  ),
                  primary: AppReplyBar(
                    hint: LocaleKeys.residentsComplaintReplyHint.tr(),
                    sendLabel: LocaleKeys.residentsComplaintSend.tr(),
                    onSend: (text) {
                      if (text.trim().isEmpty) return;
                      send(
                        () => serviceLocator<PostComplaintMessage>()(
                          PostComplaintMessageParams(
                              complaintId: complaint.id, body: text),
                        ),
                        onSuccess: (_) => reload(),
                      );
                    },
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

/// «الوحدات» with a backend (`units_list`).
class StaffResidentsUnitsScreen extends StatelessWidget {
  const StaffResidentsUnitsScreen({super.key});

  static const List<String?> _filters = [
    null,
    'occupied',
    'rented',
    'vacant',
    'suspended',
  ];

  static ResultFuture<List<List<UnitRowEntity>>> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final filter in _filters)
            serviceLocator<GetUnits>()(
              GetUnitsParams(compoundId: compoundId, filter: filter),
            ),
        ]);
        final lists = <List<UnitRowEntity>>[];
        for (final result in results) {
          final failure = result.getLeft().toNullable();
          if (failure != null) return Left(failure);
          lists.add(result.getOrElse((_) => const []));
        }
        return Right(lists);
      });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<List<UnitRowEntity>>>(
      load: _loadAll,
      hasTabBar: true,
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final units = lists[filterIndex];
            final labels = [
              LocaleKeys.commonAll.tr(),
              LocaleKeys.residentsUnitsOccupied.tr(),
              LocaleKeys.residentsUnitsRented.tr(),
              LocaleKeys.residentsUnitsVacant.tr(),
              LocaleKeys.residentsUnitsSuspended.tr(),
            ];
            return AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ResidentsUnitsBody(
                    filters: [
                      for (var i = 0; i < labels.length; i++)
                        '${labels[i]} ${ltrIsolate('${lists[i].length}')}',
                    ],
                    initialFilterIndex: filterIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    units: [
                      for (final unit in units)
                        ResidentsUnitEntity(
                          id: '${unit.unitId}',
                          icon: unit.suspended != null || unit.isRestricted
                              ? AppIcons.ban
                              : AppIcons.building,
                          name: unit.name,
                          line: [
                            unit.primaryResident,
                            unit.suspended != null
                                ? LocaleKeys.residentsUnitsSuspended.tr()
                                : ResidentsBackend.occupancyLabel(unit.occupancy),
                          ]
                              .whereType<String>()
                              .join('، '),
                        ),
                    ],
                    onUnitPressed: (entity) async {
                      await context.push(
                        ResidentsRoutes.unit(entity.id),
                        extra: units
                            .firstWhere((row) => '${row.unitId}' == entity.id),
                      );
                      await reload();
                    },
                  ),
                  if (units.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.building,
                      title: LocaleKeys.residentsBackendNoUnits.tr(),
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
