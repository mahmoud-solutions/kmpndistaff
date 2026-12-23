import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/helpers/load_all.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/presentation/selection_cubit.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_bar_chart_bar_data.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_fact_data.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../residents/domain/usecases/lift_service_restriction.dart'; //
import '../../../residents/domain/usecases/restrict_unit_services.dart';
import '../../domain/entities/finance_amount_row_entity.dart';
import '../../domain/entities/finance_backend_entities.dart';
import '../../domain/entities/finance_overdue_owner_entity.dart';
import '../../domain/usecases/confirm_finance_registration.dart';
import '../../domain/usecases/decide_finance_dispute.dart';
import '../../domain/usecases/get_finance_dispute_detail.dart';
import '../../domain/usecases/get_finance_disputes.dart';
import '../../domain/usecases/get_finance_overdue_units.dart';
import '../../domain/usecases/get_finance_registration_review.dart';
import '../../domain/usecases/get_finance_reports.dart';
import '../../domain/usecases/hold_finance_registration.dart';
import '../../domain/usecases/issue_finance_invoice_run.dart';
import '../../domain/usecases/open_finance_dispute.dart';
import '../../domain/usecases/preview_finance_invoice_run.dart';
import '../finance_routes.dart';
import '../widgets/finance_dispute/finance_dispute_body.dart';
import '../widgets/finance_issue/finance_issue_body.dart';
import '../widgets/finance_overdue/finance_overdue_body.dart';
import '../widgets/finance_registration/finance_registration_body.dart';
import '../widgets/finance_reports/finance_reports_body.dart';
import '../widgets/finance_shared/finance_amount_list_body_widget.dart';

class StaffFinanceDisputesScreen extends StatelessWidget {
  const StaffFinanceDisputesScreen({super.key});

  static const List<String> _statuses = ['new', 'answered'];

  static String _reasonLabel(String? code) => switch (code) {
        'amount_wrong' => LocaleKeys.financeBackendReasonAmountWrong.tr(),
        'already_paid' => LocaleKeys.financeBackendReasonAlreadyPaid.tr(),
        'not_my_unit' => LocaleKeys.financeBackendReasonNotMyUnit.tr(),
        'service_not_provided' =>
          LocaleKeys.financeBackendReasonServiceNotProvided.tr(),
        _ => LocaleKeys.financeBackendReasonOther.tr(),
      };

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.financeMoreDisputes.tr());
    return AppLoadView<List<List<FinanceDisputeRowEntity>>>(
      load: () => StaffCompound.run(
        (compoundId) => loadAll([
          for (final status in _statuses)
            serviceLocator<GetFinanceDisputes>()(
              GetFinanceDisputesParams(compoundId: compoundId, status: status),
            ),
        ]),
      ),
      backRow: backRow,
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final rows = lists[filterIndex];
            final labels = [
              LocaleKeys.financeDisputesNew.tr(),
              LocaleKeys.financeDisputesAnswered.tr(),
            ];
            return AppScaffold(
              backRow: backRow,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FinanceAmountListBodyWidget(
                    filters: [
                      for (var i = 0; i < labels.length; i++)
                        '${labels[i]} ${ltrIsolate('${lists[i].length}')}',
                    ],
                    initialFilterIndex: filterIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    onRowPressed: (row) async {
                      await context.push(FinanceRoutes.dispute(row.id));
                      await reload();
                    },
                    rows: [
                      for (final row in rows)
                        FinanceAmountRowEntity(
                          id: row.disputeId,
                          icon: AppIcons.messageSquareWarning,
                          title: [row.unitName, row.submitterName]
                              .whereType<String>()
                              .join(' · '),
                          line: [row.billNumber, _reasonLabel(row.reason)]
                              .whereType<String>()
                              .join(' · '),
                          amount: formatMoney(row.balancePiastres / 100),
                        ),
                    ],
                  ),
                  if (rows.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.messageSquareWarning,
                      title: LocaleKeys.financeBackendNone.tr(),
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

class StaffFinanceDisputeScreen extends StatefulWidget {
  const StaffFinanceDisputeScreen({super.key, required this.disputeId});

  final String disputeId;

  @override
  State<StaffFinanceDisputeScreen> createState() =>
      _StaffFinanceDisputeScreenState();
}

class _StaffFinanceDisputeScreenState extends State<StaffFinanceDisputeScreen> {
  static const List<String> _decisionCodes = ['cancel', 'reduce', 'reject'];

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  int _decisionIndex = 0;
  bool _openedCalled = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _markOpenedIfNeeded(FinanceDisputeDetailEntity detail) {
    if (_openedCalled || detail.status != 'new') return;
    _openedCalled = true;
    unawaited(serviceLocator<OpenFinanceDispute>()(widget.disputeId));
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.financeDisputeTitle.tr());
    return AppLoadView<FinanceDisputeDetailEntity>(
      load: () => serviceLocator<GetFinanceDisputeDetail>()(widget.disputeId),
      backRow: backRow,
      builder: (context, detail, reload) {
        _markOpenedIfNeeded(detail);
        final resident = detail.submitterName ?? detail.unitName ?? '';
        final isArabic = context.locale.languageCode == 'ar';
        final billTitle = isArabic
            ? (detail.billTitleAr ?? detail.billTitleEn ?? detail.billNumber)
            : (detail.billTitleEn ?? detail.billTitleAr ?? detail.billNumber);
        final amountText = formatMoney(detail.balancePiastres / 100);
        final headerTitle =
            [billTitle, amountText].whereType<String>().join(' · ');
        final residentText =
            [
          StaffFinanceDisputesScreen._reasonLabel(detail.reason),
          detail.details,
        ].whereType<String>().join('\n');
        final isAnswered = detail.decision != null ||
            detail.status == 'answered' ||
            detail.status == 'decided';
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: FinanceDisputeBody(
              title: headerTitle,
              residentName: resident,
              residentText: residentText,
              initialDecisionIndex: _decisionIndex,
              onDecisionSelected: (index) =>
                  setState(() => _decisionIndex = index),
              newAmountController:
                  !isAnswered && _decisionIndex == 1 ? _amountController : null,
              newAmountLabel: LocaleKeys.financeBackendNewAmountLabel.tr(),
              noteController: !isAnswered ? _noteController : null,
              noteLabel: LocaleKeys.financeBackendNoteLabel.tr(),
              decisions: [
                AppChoiceData(
                  icon: AppIcons.circleX,
                  title: LocaleKeys.financeDisputeCancel.tr(),
                  line: LocaleKeys.financeDisputeCancelLine.tr(),
                ),
                AppChoiceData(
                  icon: AppIcons.percent,
                  title: LocaleKeys.financeDisputeReduce.tr(),
                  line: LocaleKeys.financeDisputeReduceLine.tr(),
                ),
                AppChoiceData(
                  icon: AppIcons.ban,
                  title: LocaleKeys.financeDisputeReject.tr(),
                  line: LocaleKeys.financeDisputeRejectLine.tr(),
                ),
              ],
            ),
            pinned: isAnswered
                ? null
                : AppPinnedActions(
                    explanation: LocaleKeys.financeDisputeHint
                        .tr(namedArgs: {'name': resident}),
                    primary: AppPrimaryButton(
                      label: LocaleKeys.financeDisputeSend.tr(),
                      icon: AppIcons.send,
                      isLoading: isBusy,
                      onPressed: () {
                        final decision = _decisionCodes[_decisionIndex];
                        int? newAmountPiastres;
                        if (decision == 'reduce') {
                          final parsed = double.tryParse(
                            _amountController.text.trim().replaceAll(',', ''),
                          );
                          if (parsed == null || parsed < 0) {
                            context.showAppMessage(
                                LocaleKeys.financeBackendInvalidAmount.tr());
                            return;
                          }
                          newAmountPiastres = (parsed * 100).round();
                        }
                        send(
                          () => serviceLocator<DecideFinanceDispute>()(
                            DecideFinanceDisputeParams(
                              disputeId: detail.disputeId,
                              decision: decision,
                              newAmountPiastres: newAmountPiastres,
                              note: _noteController.text,
                            ),
                          ),
                          onSuccess: (_) {
                            context.showAppMessage(
                                LocaleKeys.financeBackendDisputeSent.tr());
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

class StaffFinanceOverdueScreen extends StatelessWidget {
  const StaffFinanceOverdueScreen({super.key});

  static const List<String> _ages = ['lt30', '30to90', 'gt90'];

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.financeMoreOverdue.tr());
    return AppLoadView<List<List<FinanceOverdueUnitRowEntity>>>(
      load: () => StaffCompound.run(
        (compoundId) => loadAll([
          for (final age in _ages)
            serviceLocator<GetFinanceOverdueUnits>()(
              GetFinanceOverdueUnitsParams(compoundId: compoundId, age: age),
            ),
        ]),
      ),
      backRow: backRow,
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(1),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, rangeIndex) {
        final rows = lists[rangeIndex];
        final unitCount = rows.isNotEmpty && rows.first.unitCount > 0
            ? rows.first.unitCount
            : rows.length;
        final totalPiastres = rows.isNotEmpty && rows.first.totalPiastres > 0
            ? rows.first.totalPiastres
            : rows.fold<int>(0, (sum, row) => sum + row.overduePiastres);
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FinanceOverdueBody(
                  ranges: [
                    '${LocaleKeys.financeOverdueUnder30.tr()} ${ltrIsolate('${lists[0].length}')}',
                    '${LocaleKeys.financeOverdueFrom30to90.tr()} ${ltrIsolate('${lists[1].length}')}',
                    '${LocaleKeys.financeOverdueOver90.tr()} ${ltrIsolate('${lists[2].length}')}',
                  ],
                  initialRangeIndex: rangeIndex,
                  onRangeSelected: context.read<SelectionCubit>().select,
                  facts: [
                    AppFactData(
                      number: ltrIsolate('$unitCount'),
                      words: LocaleKeys.financeOverdueUnits.tr(),
                    ),
                    AppFactData(
                      number: ltrIsolate(
                        formatThousands((totalPiastres / 100).round()),
                      ),
                      words: LocaleKeys.financeOverdueTotal.tr(),
                    ),
                  ],
                  actionLabel: LocaleKeys.financeBackendRestrictServices.tr(),
                  actionIcon: AppIcons.ban,
                  owners: [
                    for (final row in rows)
                      () {
                        final title = [row.unitName, row.ownerName]
                            .whereType<String>()
                            .join(' · ');
                        return FinanceOverdueOwnerEntity(
                          id: '${row.unitId}',
                          letter: firstLetter(title),
                          title: title,
                          restrictionId: row.restrictionId, //
                          line: [ //
                            LocaleKeys.financeOverdueLine.tr( //
                              namedArgs: { //
                                'amount': //
                                    formatMoney(row.overduePiastres / 100), //
                                'days': ltrIsolate('${row.daysOverdue}'), //
                              }, //
                            ), //
                            if (row.restrictionId != null) //
                              LocaleKeys.financeOverdueV2Restricted.tr(), //
                          ].join(' · '), //
                        );
                      }(),
                  ],
                  onLiftPressed: isBusy //
                      ? null //
                      : (owner) async { //
                          final restrictionId = owner.restrictionId; //
                          if (restrictionId == null) return; //
                          await send( //
                            () => serviceLocator<LiftServiceRestriction>()( //
                                restrictionId), //
                            onSuccess: (_) { //
                              context.showAppMessage( //
                                  LocaleKeys.financeOverdueV2Lifted.tr()); //
                            }, //
                          ); //
                          await reload(); //
                        }, //
                  onRemindPressed: isBusy
                      ? null
                      : (owner) async { //
                          final unitId = int.tryParse(owner.id);
                          if (unitId == null) return;
                          await send( //
                            () => serviceLocator<RestrictUnitServices>()(
                              RestrictUnitServicesParams(
                                unitId: unitId,
                                services: const [
                                  'facility_booking',
                                  'visitor_passes',
                                ],
                                reason: 'unpaid_dues', //
                                note: LocaleKeys //
                                    .financeBackendRestrictOverdueReason //
                                    .tr(), //
                              ),
                            ),
                            onSuccess: (_) {
                              context.showAppMessage(LocaleKeys
                                  .financeBackendServicesRestricted
                                  .tr());
                            },
                          );
                          await reload(); //
                        },
                ),
                if (rows.isEmpty)
                  AppStatusBody.message(
                    icon: AppIcons.circleCheck,
                    title: LocaleKeys.financeBackendNone.tr(),
                    line: '',
                  ),
              ],
            ),
          ),
        );
          },
        ),
      ),
    );
  }
}

class StaffFinanceReportsScreen extends StatelessWidget {
  const StaffFinanceReportsScreen({super.key});

  static const List<String> _ranges = ['6m', '1y', 'all'];

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.financeMoreReports.tr());
    return AppLoadView<List<FinanceReportEntity>>(
      load: () => StaffCompound.run(
        (compoundId) => loadAll([
          for (final range in _ranges)
            serviceLocator<GetFinanceReports>()(
              GetFinanceReportsParams(compoundId: compoundId, range: range),
            ),
        ]),
      ),
      backRow: backRow,
      builder: (context, reports, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, periodIndex) {
        final report = reports[periodIndex];
        final totalCollectedPiastres = report.months.fold<int>(
          0,
          (sum, m) => sum + m.collectedPiastres,
        );
        final peakPiastres = report.months.fold<int>(
          0,
          (maxVal, m) =>
              m.collectedPiastres > maxVal ? m.collectedPiastres : maxVal,
        );
        return AppScaffold(
          backRow: backRow,
          body: FinanceReportsBody(
            periods: [
              LocaleKeys.financeReportsMonths6.tr(),
              LocaleKeys.financeReportsYear.tr(),
              LocaleKeys.financeReportsAllTime.tr(),
            ],
            initialPeriodIndex: periodIndex,
            onPeriodSelected: context.read<SelectionCubit>().select,
            bars: [
              for (final m in report.months)
                AppBarChartBarData(
                  label: m.month.length >= 7 ? m.month.substring(5) : m.month,
                  value: (m.collectedPiastres / 100000).round(),
                  peakLabel:
                      m.collectedPiastres == peakPiastres && peakPiastres > 0
                          ? formatMoney(m.collectedPiastres / 100)
                          : null,
                ),
            ],
            facts: [
              AppFactData(
                number: ltrIsolate(
                  formatThousands((totalCollectedPiastres / 100).round()),
                ),
                words: LocaleKeys.financeBackendTotalCollected.tr(),
              ),
              AppFactData(
                number: ltrIsolate(
                  formatThousands((report.overduePiastres / 100).round()),
                ),
                words: LocaleKeys.financeReportsOverdue.tr(),
              ),
              AppFactData(
                number: ltrIsolate(
                  formatThousands((report.refundedPiastres / 100).round()),
                ),
                words: LocaleKeys.financeReportsRefunded.tr(),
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

class StaffFinanceIssueScreen extends StatefulWidget {
  const StaffFinanceIssueScreen({super.key});

  @override
  State<StaffFinanceIssueScreen> createState() =>
      _StaffFinanceIssueScreenState();
}

class _StaffFinanceIssueScreenState extends State<StaffFinanceIssueScreen> {
  static const List<String> _periodCodes = ['monthly', 'quarterly', 'yearly'];

  late final TextEditingController _feeTypeController =
      TextEditingController(text: 'maintenance');
  late final TextEditingController _dueDateController =
      TextEditingController(text: _defaultDueDate());
  int _periodIndex = 0;
  FinanceInvoicePreviewEntity? _preview;

  static String _isoDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  static String _defaultPeriodStart() {
    final now = DateTime.now();
    return _isoDate(DateTime(now.year, now.month, 1));
  }

  static String _defaultDueDate() {
    final now = DateTime.now();
    return _isoDate(DateTime(now.year, now.month + 1, 1));
  }

  @override
  void dispose() {
    _feeTypeController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    final count = preview?.count ?? 0;
    final total = preview?.totalPiastres ?? 0;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.financeHomeIssueInvoices.tr()),
        body: FinanceIssueBody(
          periods: [
            LocaleKeys.financeIssueMonthly.tr(),
            LocaleKeys.financeIssueQuarterly.tr(),
            LocaleKeys.financeIssueYearly.tr(),
          ],
          initialPeriodIndex: _periodIndex,
          onPeriodSelected: (index) => setState(() {
            _periodIndex = index;
            _preview = null;
          }),
          feeType: LocaleKeys.financeIssueMaintenanceFees.tr(),
          feeTypeController: _feeTypeController,
          units: LocaleKeys.financeIssueAllUnits.tr(),
          dueDate: _dueDateController.text,
          dueDateController: _dueDateController,
          facts: [
            AppFactData(
              number: ltrIsolate('$count'),
              words: LocaleKeys.financeIssueToIssue.tr(),
            ),
            AppFactData(
              number: ltrIsolate(formatThousands((total / 100).round())),
              words: LocaleKeys.financeIssueTotal.tr(),
            ),
          ],
        ),
        pinned: AppPinnedActions(
          secondary: AppSecondaryButton(
            label: LocaleKeys.financeIssuePreview.tr(),
            icon: AppIcons.eye,
            onPressed: isBusy
                ? null
                : () => send<FinanceInvoicePreviewEntity>(
                      () => StaffCompound.run(
                        (compoundId) =>
                            serviceLocator<PreviewFinanceInvoiceRun>()(
                          PreviewFinanceInvoiceRunParams(
                            compoundId: compoundId,
                            billType: _feeTypeController.text.trim().isEmpty
                                ? 'maintenance'
                                : _feeTypeController.text.trim(),
                            period: _periodCodes[_periodIndex],
                            periodStart: _defaultPeriodStart(),
                            dueOn: _dueDateController.text.trim(),
                            unitIds: null,
                          ),
                        ),
                      ),
                      onSuccess: (result) => setState(() => _preview = result),
                    ),
          ),
          primary: AppPrimaryButton(
            label: LocaleKeys.financeIssueIssueCount
                .tr(namedArgs: {'count': '$count'}),
            icon: AppIcons.filePlus,
            isLoading: isBusy,
            onPressed: () async {
              final currentPreview = _preview;
              if (currentPreview == null) {
                context
                    .showAppMessage(LocaleKeys.financeBackendPreviewFirst.tr());
                return;
              }
              final confirmed = await showAppConfirmSheet(
                context,
                icon: AppIcons.filePlus,
                title: LocaleKeys.financeIssueConfirmTitle
                    .tr(namedArgs: {'count': '${currentPreview.count}'}),
                message: LocaleKeys.financeIssueConfirmLine.tr(),
                confirmLabel: LocaleKeys.financeIssueConfirm.tr(),
                confirmIcon: AppIcons.check,
                cancelLabel: LocaleKeys.commonBack.tr(),
              );
              if (!confirmed || !context.mounted) return;
              await send(
                () => StaffCompound.run(
                  (compoundId) => serviceLocator<IssueFinanceInvoiceRun>()(
                    IssueFinanceInvoiceRunParams(
                      compoundId: compoundId,
                      billType: _feeTypeController.text.trim().isEmpty
                          ? 'maintenance'
                          : _feeTypeController.text.trim(),
                      period: _periodCodes[_periodIndex],
                      periodStart: _defaultPeriodStart(),
                      dueOn: _dueDateController.text.trim(),
                      unitIds: null,
                      expectedCount: currentPreview.count,
                      expectedTotalPiastres: currentPreview.totalPiastres,
                    ),
                  ),
                ),
                onSuccess: (_) {
                  context.showAppMessage(
                      LocaleKeys.financeBackendInvoicesIssued.tr());
                  context.go(FinanceRoutes.invoices);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class StaffFinanceRegistrationScreen extends StatelessWidget {
  const StaffFinanceRegistrationScreen({
    super.key,
    required this.registrationId,
  });

  final String registrationId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.financeRegistrationTitle.tr());
    return AppLoadView<FinanceRegistrationReviewEntity>(
      load: () =>
          serviceLocator<GetFinanceRegistrationReview>()(registrationId),
      backRow: backRow,
      builder: (context, review, reload) {
        final name = review.name ?? '';
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: FinanceRegistrationBody(
              letter: firstLetter(name),
              name: name,
              line: review.unitName != null
                  ? LocaleKeys.financeRegistrationOwnerOf
                      .tr(namedArgs: {'unit': review.unitName!})
                  : (review.role ?? ''),
              facts: [
                if (review.status != null)
                  AppInfoLineData(
                    icon: AppIcons.keyRound,
                    label: LocaleKeys.financeRegistrationUnitStatus.tr(),
                    value: review.status!,
                  ),
                AppInfoLineData(
                  icon: AppIcons.wallet,
                  label: LocaleKeys.financeBackendOpenDues.tr(),
                  value: review.openDuesPiastres == 0
                      ? LocaleKeys.financeRegistrationNone.tr()
                      : formatMoney(review.openDuesPiastres / 100),
                ),
              ],
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.financeRegistrationHint
                  .tr(namedArgs: {'name': name}),
              secondary: AppSecondaryButton(
                label: LocaleKeys.financeRegistrationSuspend.tr(),
                icon: AppIcons.circlePause,
                onPressed: isBusy
                    ? null
                    : () => send(
                          () => serviceLocator<HoldFinanceRegistration>()(
                            HoldFinanceRegistrationParams(
                              registrationId: review.id,
                              note:
                                  LocaleKeys.financeBackendFinanceNoteHold.tr(),
                              expectedVersion: review.version,
                            ),
                          ),
                          onSuccess: (_) {
                            context.showAppMessage(
                                LocaleKeys.financeBackendRegistrationHeld.tr());
                            context.pop();
                          },
                        ),
              ),
              primary: AppPrimaryButton(
                label: LocaleKeys.financeRegistrationConfirm.tr(),
                icon: AppIcons.badgeCheck,
                isLoading: isBusy,
                onPressed: () => send(
                  () => serviceLocator<ConfirmFinanceRegistration>()(
                    ConfirmFinanceRegistrationParams(
                      registrationId: review.id,
                      note: LocaleKeys.financeBackendFinanceNoteOk.tr(),
                      expectedVersion: review.version,
                    ),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.financeBackendRegistrationConfirmed.tr());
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
