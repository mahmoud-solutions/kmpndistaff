import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../../auth/presentation/staff_compound.dart';
import '../../../../domain/entities/finance_issue_form_entity.dart';
import '../../../../domain/usecases/get_finance_unit_targets_use_case.dart';
import '../../../../domain/usecases/issue_finance_invoice_run.dart';
import '../../../../domain/usecases/preview_finance_invoice_run.dart';
import '../../../../helpers/finance_helpers.dart';
import 'finance_issue_state.dart';

class FinanceIssueCubit extends Cubit<FinanceIssueState> {
  FinanceIssueCubit(
    this.getFinanceUnitTargetsUseCase,
    this.previewFinanceInvoiceRun,
    this.issueFinanceInvoiceRun, {
    required DateTime today,
  }) : super(FinanceIssueInitialState(
          form: FinanceIssueFormEntity(
            period: financeIssuePeriodCodes.first,
            feeType: financeIssueFeeTypeCodes.first,
            dueOn: getDefaultDueDate(today),
          ),
        )) {
    searchController.addListener(_putQuery);
  }

  final GetFinanceUnitTargetsUseCase getFinanceUnitTargetsUseCase;
  final PreviewFinanceInvoiceRun previewFinanceInvoiceRun;
  final IssueFinanceInvoiceRun issueFinanceInvoiceRun;

  final TextEditingController searchController = TextEditingController();
  int _previewRequest = 0;

  Future<void> getTargets() async {
    final result = await StaffCompound.run(getFinanceUnitTargetsUseCase.call);
    result.fold(
      (failure) => emit(FinanceIssueFailureState(
          message: failure.toLocalizedMessage(), form: state.form)),
      (buildings) => emit(FinanceIssueSuccessState(
          form: state.form.copyWith(buildings: buildings))),
    );
    await getPreview();
  }

  void selectPeriod(String period) =>
      _putForm(state.form.copyWith(period: period));

  void selectFeeType(String feeType) =>
      _putForm(state.form.copyWith(feeType: feeType));

  void putDueOn(DateTime dueOn) => _putForm(state.form.copyWith(dueOn: dueOn));

  void selectAllOwners(bool isAllOwners) =>
      _putForm(state.form.copyWith(isAllOwners: isAllOwners));

  void selectBuilding(int buildingId) {
    searchController.clear();
    _putForm(state.form.copyWith(buildingId: buildingId, query: ''));
  }

  void toggleUnit(int unitId) => _putForm(state.form
      .copyWith(unitIds: getToggledIds(state.form.unitIds, unitId)));

  void _putQuery() => emit(FinanceIssueSuccessState(
      form: state.form.copyWith(query: searchController.text)));

  void _putForm(FinanceIssueFormEntity form) {
    emit(FinanceIssueSuccessState(form: form.copyWith(clearPreview: true)));
    getPreview();
  }

  Future<void> getPreview() async {
    final form = state.form;
    if (!form.isAllOwners && form.unitIds.isEmpty) return;
    final request = ++_previewRequest;
    emit(FinanceIssueSuccessState(form: form.copyWith(isPreviewLoading: true)));
    final result = await StaffCompound.run(
      (compoundId) => previewFinanceInvoiceRun(PreviewFinanceInvoiceRunParams(
        compoundId: compoundId,
        billType: form.feeType,
        period: form.period,
        periodStart: getIsoDate(
            getPeriodStart(period: form.period, dueOn: form.dueOn)),
        dueOn: getIsoDate(form.dueOn),
        unitIds: form.isAllOwners ? null : form.unitIds,
      )),
    );
    if (request != _previewRequest) return;
    result.fold(
      (failure) => emit(FinanceIssueFailureState(
          message: failure.toLocalizedMessage(),
          form: state.form.copyWith(isPreviewLoading: false))),
      (preview) => emit(FinanceIssueSuccessState(
          form: state.form
              .copyWith(preview: preview, isPreviewLoading: false))),
    );
  }

  Future<void> postIssue() async {
    final form = state.form;
    final preview = form.preview;
    if (preview == null || preview.count == 0) return;
    emit(FinanceIssueIssueLoadingState(form: form));
    final result = await StaffCompound.run(
      (compoundId) => issueFinanceInvoiceRun(IssueFinanceInvoiceRunParams(
        compoundId: compoundId,
        billType: form.feeType,
        period: form.period,
        periodStart: getIsoDate(
            getPeriodStart(period: form.period, dueOn: form.dueOn)),
        dueOn: getIsoDate(form.dueOn),
        unitIds: form.isAllOwners ? null : form.unitIds,
        expectedCount: preview.count,
        expectedTotalPiastres: preview.totalPiastres,
      )),
    );
    result.fold(
      (failure) => emit(FinanceIssueFailureState(
          message: failure.toLocalizedMessage(), form: form)),
      (_) => emit(FinanceIssueIssueSuccessState(form: form)),
    );
  }

  @override
  Future<void> close() {
    searchController.dispose();
    return super.close();
  }
}
