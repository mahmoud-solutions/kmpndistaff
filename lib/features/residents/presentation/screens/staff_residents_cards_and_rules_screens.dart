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
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../gate/presentation/widgets/gate_backend/gate_resident_picker_sheet_widget.dart';
import '../../domain/entities/residents_backend_entities.dart';
import '../../domain/entities/residents_card_entity.dart';
import '../../domain/usecases/block_resident_credential.dart';
import '../../domain/usecases/get_resident_cards.dart';
import '../../domain/usecases/get_resident_profile.dart';
import '../../domain/usecases/issue_resident_credential.dart';
import '../../domain/usecases/preview_visitor_rules_impact.dart';
import '../../domain/usecases/save_visitor_rules.dart';
import '../residents_routes.dart';
import '../widgets/residents_block_card/residents_block_card_body.dart';
import '../widgets/residents_cards/residents_cards_body.dart';
import '../widgets/residents_edit_rule/residents_edit_rule_body.dart';
import '../widgets/residents_issue_card/residents_issue_card_body.dart';

class StaffResidentsCardsScreen extends StatelessWidget {
  const StaffResidentsCardsScreen({super.key});

  static const List<String> _filters = ['active', 'lost_reports', 'blocked'];

  static IconData _iconOfKind(String kind) => switch (kind) {
        'rfid_fob' => AppIcons.keyRound,
        'printed_qr' => AppIcons.smartphone,
        'plate' => AppIcons.car,
        _ => AppIcons.creditCard,
      };

  static ResultFuture<Map<String, List<ResidentCardRowEntity>>> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final filter in _filters)
            serviceLocator<GetResidentCards>()(
              GetResidentCardsParams(compoundId: compoundId, filter: filter),
            ),
        ]);
        final lists = <String, List<ResidentCardRowEntity>>{};
        for (var i = 0; i < results.length; i++) {
          final failure = results[i].getLeft().toNullable();
          if (failure != null) return Left(failure);
          lists[_filters[i]] = results[i].getOrElse((_) => const []);
        }
        return Right(lists);
      });

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.residentsMoreCards.tr());
    final filterLabels = [
      LocaleKeys.residentsCardsActive.tr(),
      LocaleKeys.residentsCardsLostReports.tr(),
      LocaleKeys.residentsCardsBlocked.tr(),
    ];
    return AppLoadView<Map<String, List<ResidentCardRowEntity>>>(
      load: _loadAll,
      backRow: backRow,
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final cards =
                lists[_filters[filterIndex]] ?? const <ResidentCardRowEntity>[];
            return AppScaffold(
              backRow: backRow,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ResidentsCardsBody(
                    filters: [
                      for (var i = 0; i < _filters.length; i++)
                        '${filterLabels[i]} ${ltrIsolate('${(lists[_filters[i]] ?? const []).length}')}',
                    ],
                    initialFilterIndex: filterIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    statusLabel: filterLabels[filterIndex],
                    cards: [
                      for (final card in cards)
                        ResidentsCardEntity(
                          id: card.credentialId,
                          icon: _iconOfKind(card.kind),
                          residentName: card.holderName,
                          line: [card.unitName, card.serial]
                              .whereType<String>()
                              .where((part) => part.isNotEmpty)
                              .join(' · '),
                        ),
                    ],
                    onCardPressed: (card) async {
                      await context.push(
                        ResidentsRoutes.blockCard(card.id),
                        extra: cards
                            .firstWhere((row) => row.credentialId == card.id),
                      );
                      await reload();
                    },
                  ),
                  if (cards.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.creditCard,
                      title: LocaleKeys.residentsBackendNoCards.tr(),
                      line: '',
                    ),
                ],
              ),
              pinned: AppPinnedActions(
                primary: AppPrimaryButton(
                  label: LocaleKeys.residentsCardsIssue.tr(),
                  icon: AppIcons.plus,
                  onPressed: () async {
                    await context.push(ResidentsRoutes.issueCard);
                    await reload();
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class StaffResidentsBlockCardScreen extends StatefulWidget {
  const StaffResidentsBlockCardScreen({
    super.key,
    required this.credentialId,
    this.card,
  });

  final String credentialId;
  final ResidentCardRowEntity? card;

  @override
  State<StaffResidentsBlockCardScreen> createState() =>
      _StaffResidentsBlockCardScreenState();
}

class _StaffResidentsBlockCardScreenState
    extends State<StaffResidentsBlockCardScreen> {
  static const List<String> _reasons = ['lost', 'stolen', 'other'];
  int _reasonIndex = 0;
  bool _replacement = true;

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final holderName = card?.holderName ?? '';
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsBlockCardTitle.tr()),
        body: ResidentsBlockCardBody(
          cardTitle: holderName.isNotEmpty
              ? LocaleKeys.residentsBlockCardCardOf
                  .tr(namedArgs: {'name': holderName})
              : LocaleKeys.residentsBlockCardTitle.tr(),
          cardLine: [card?.unitName, card?.serial]
              .whereType<String>()
              .where((part) => part.isNotEmpty)
              .join(' · '),
          reasons: [
            AppChoiceData(
              icon: AppIcons.searchX,
              title: LocaleKeys.residentsBlockCardLost.tr(),
              line: LocaleKeys.residentsBlockCardLostLine
                  .tr(namedArgs: {'name': holderName}),
            ),
            AppChoiceData(
              icon: AppIcons.shieldAlert,
              title: LocaleKeys.residentsBlockCardStolen.tr(),
              line: LocaleKeys.residentsBlockCardStolenLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.circleHelp,
              title: LocaleKeys.residentsBlockCardOther.tr(),
              line: LocaleKeys.residentsBlockCardOtherLine.tr(),
            ),
          ],
          onReasonSelected: (index) => _reasonIndex = index,
          onReplacementChanged: (value) => _replacement = value,
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.residentsBlockCardHint.tr(),
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsBlockCardBlock.tr(),
            icon: AppIcons.ban,
            isLoading: isBusy,
            onPressed: () => send(
              () => serviceLocator<BlockResidentCredential>()(
                BlockResidentCredentialParams(
                  credentialId: widget.credentialId,
                  reason: _reasons[_reasonIndex],
                  replacement: _replacement,
                ),
              ),
              onSuccess: (_) {
                context.showAppMessage(
                    LocaleKeys.residentsBackendCardBlocked.tr());
                context.pop();
              },
            ),
          ),
        ),
      ),
    );
  }
}

class StaffResidentsIssueCardScreen extends StatefulWidget {
  const StaffResidentsIssueCardScreen({super.key});

  @override
  State<StaffResidentsIssueCardScreen> createState() =>
      _StaffResidentsIssueCardScreenState();
}

class _StaffResidentsIssueCardScreenState
    extends State<StaffResidentsIssueCardScreen> {
  static const List<String> _kinds = ['printed_qr', 'card', 'rfid_fob'];
  final TextEditingController _residentController = TextEditingController();
  final TextEditingController _serialController = TextEditingController();
  String? _membershipId;
  String _residentName = '';
  int _typeIndex = 1;

  @override
  void dispose() {
    _residentController.dispose();
    _serialController.dispose();
    super.dispose();
  }

  void _pickResident() {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GateResidentPickerSheetWidget(
        onPicked: (match) async {
          Navigator.pop(sheetContext);
          if (match.profileId == 0) return;
          final result =
              await serviceLocator<GetResidentProfile>()(match.profileId);
          if (!mounted) return;
          result.match(
            context.showFailureMessage,
            (profile) {
              final membership = profile.primaryMembership;
              setState(() {
                _membershipId = membership?.membershipId;
                _residentName = match.name;
                _residentController.text =
                    [match.name, match.unitName].whereType<String>().join('، ');
              });
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsCardsIssue.tr()),
        body: ResidentsIssueCardBody(
          initialResident: '',
          residentController: _residentController,
          serialController: _serialController,
          onResidentTap: _pickResident,
          onTypeSelected: (index) => _typeIndex = index,
          types: [
            AppChoiceData(
              icon: AppIcons.smartphone,
              title: LocaleKeys.residentsIssueCardPhone.tr(),
              line: LocaleKeys.residentsIssueCardPhoneLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.creditCard,
              title: LocaleKeys.residentsIssueCardCard.tr(),
              line: LocaleKeys.residentsIssueCardCardLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.keyRound,
              title: LocaleKeys.residentsIssueCardFob.tr(),
              line: LocaleKeys.residentsIssueCardFobLine.tr(),
            ),
          ],
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.residentsIssueCardHint
              .tr(namedArgs: {'name': _residentName}),
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsIssueCardActivate.tr(),
            icon: AppIcons.badgeCheck,
            isLoading: isBusy,
            onPressed: () {
              final membershipId = _membershipId;
              if (membershipId == null) {
                context.showAppMessage(
                    LocaleKeys.residentsBackendChooseResidentFirst.tr());
                return;
              }
              send(
                () => serviceLocator<IssueResidentCredential>()(
                  IssueResidentCredentialParams(
                    membershipId: membershipId,
                    kind: _kinds[_typeIndex],
                    serial: _serialController.text.trim().isEmpty
                        ? null
                        : _serialController.text.trim(),
                  ),
                ),
                onSuccess: (_) {
                  context.showAppMessage(
                      LocaleKeys.residentsBackendCardIssued.tr());
                  context.pop();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class StaffResidentsEditRuleScreen extends StatefulWidget {
  const StaffResidentsEditRuleScreen({
    super.key,
    required this.ruleKind,
    this.initialRule,
  });

  final String ruleKind;
  final VisitorRuleEntity? initialRule;

  @override
  State<StaffResidentsEditRuleScreen> createState() =>
      _StaffResidentsEditRuleScreenState();
}

class _StaffResidentsEditRuleScreenState
    extends State<StaffResidentsEditRuleScreen> {
  static const List<int> _durationHours = [4, 8, 12, 24];

  late final TextEditingController _fromController = TextEditingController(
    text: _hhmm(widget.initialRule?.allowedFrom) ?? '08:00',
  );
  late final TextEditingController _toController = TextEditingController(
    text: _hhmm(widget.initialRule?.allowedUntil) ?? '23:00',
  );
  late int _durationIndex = _initialDurationIndex();
  VisitorRulesImpactEntity? _impact;

  static String? _hhmm(String? value) {
    if (value == null || value.isEmpty) return null;
    return value.length >= 5 ? value.substring(0, 5) : value;
  }

  int _initialDurationIndex() {
    final hours = widget.initialRule?.maxWindowHours;
    if (hours == null) return 2;
    final idx = _durationHours.indexOf(hours);
    return idx >= 0 ? idx : 2;
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildChange() => {
        'rules': [
          {
            'kind': widget.ruleKind,
            'allowed_from': _fromController.text.trim(),
            'allowed_until': _toController.text.trim(),
            'max_window_hours': _durationHours[_durationIndex],
            'blocked_weekdays': widget.initialRule?.blockedWeekdays ?? const [],
          },
        ],
      };

  @override
  Widget build(BuildContext context) {
    final impact = _impact;
    final impactLine = impact == null
        ? LocaleKeys.residentsBackendRulesPreview.tr()
        : LocaleKeys.residentsBackendRulesImpactSummary.tr(namedArgs: {
            'passes': ltrIsolate('${impact.affectedPasses}'),
            'owners': ltrIsolate('${impact.ownersToNotify}'),
          });
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.residentsRulesEditTitle.tr()),
        body: ResidentsEditRuleBody(
          fromTime: _fromController.text,
          toTime: _toController.text,
          fromController: _fromController,
          toController: _toController,
          durations: [
            LocaleKeys.residentsRulesHours4.tr(),
            LocaleKeys.residentsRulesHours8.tr(),
            LocaleKeys.residentsRulesHours12.tr(),
            LocaleKeys.residentsRulesFullDay.tr(),
          ],
          initialDurationIndex: _durationIndex,
          onDurationSelected: (index) => setState(() {
            _durationIndex = index;
            _impact = null;
          }),
          impactLine: impactLine,
        ),
        pinned: AppPinnedActions(
          secondary: AppSecondaryButton(
            label: LocaleKeys.residentsBackendRulesPreview.tr(),
            icon: AppIcons.info,
            onPressed: isBusy
                ? null
                : () => send<VisitorRulesImpactEntity>(
                      () => StaffCompound.run(
                        (compoundId) =>
                            serviceLocator<PreviewVisitorRulesImpact>()(
                          PreviewVisitorRulesImpactParams(
                            compoundId: compoundId,
                            change: _buildChange(),
                          ),
                        ),
                      ),
                      onSuccess: (preview) => setState(() => _impact = preview),
                    ),
          ),
          primary: AppPrimaryButton(
            label: LocaleKeys.residentsRulesSave.tr(),
            icon: AppIcons.check,
            isLoading: isBusy,
            onPressed: () {
              final change = _buildChange();
              if (impact == null) {
                send<VisitorRulesImpactEntity>(
                  () => StaffCompound.run(
                    (compoundId) => serviceLocator<PreviewVisitorRulesImpact>()(
                      PreviewVisitorRulesImpactParams(
                        compoundId: compoundId,
                        change: change,
                      ),
                    ),
                  ),
                  onSuccess: (preview) => setState(() => _impact = preview),
                );
                return;
              }
              send(
                () => StaffCompound.run(
                  (compoundId) => serviceLocator<SaveVisitorRules>()(
                    SaveVisitorRulesParams(
                      compoundId: compoundId,
                      change: change,
                      expectedImpact: impact.affectedPasses,
                    ),
                  ),
                ),
                onSuccess: (_) {
                  context.showAppMessage(
                      LocaleKeys.residentsBackendRulesSaved.tr());
                  context.pop();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
