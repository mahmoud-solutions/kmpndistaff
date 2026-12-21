import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../domain/entities/desk_lost_report_entity.dart';
import '../../../../domain/usecases/get_lost_reports_for_item_use_case.dart';
import '../../../../domain/usecases/put_found_item_handed_over_use_case.dart';
import '../../../../helpers/desk_lost_helpers.dart';
import 'desk_lost_item_handover_state.dart';

class DeskLostItemHandoverCubit extends Cubit<DeskLostItemHandoverState> {
  DeskLostItemHandoverCubit(
    this.getLostReportsForItemUseCase,
    this.putFoundItemHandedOverUseCase, {
    required this.foundItemId,
  }) : super(const DeskLostItemHandoverInitialState());

  final GetLostReportsForItemUseCase getLostReportsForItemUseCase;
  final PutFoundItemHandedOverUseCase putFoundItemHandedOverUseCase;
  final String foundItemId;

  Future<void> getLostReports() async {
    emit(const DeskLostItemHandoverLoadingState());
    final result = await getLostReportsForItemUseCase(foundItemId);
    result.fold(
      (failure) => emit(
          DeskLostItemHandoverFailureState(message: failure.toLocalizedMessage())),
      (reports) => emit(reports.isEmpty
          ? const DeskLostItemHandoverEmptyState()
          : DeskLostItemHandoverSuccessState(
              reports: reports,
              isLikelyOnly: getDefaultIsLikelyOnly(reports))),
    );
  }

  void selectFilter(bool isLikelyOnly) => emit(DeskLostItemHandoverSuccessState(
      reports: state.reports, isLikelyOnly: isLikelyOnly));

  Future<void> putFoundItemHandedOver(DeskLostReportEntity report) async {
    final reports = state.reports;
    final isLikelyOnly = state.isLikelyOnly;
    emit(DeskLostItemHandoverHandOverLoadingState(
        reports: reports, isLikelyOnly: isLikelyOnly));
    final result = await putFoundItemHandedOverUseCase(
      PutFoundItemHandedOverParams(
          foundItemId: foundItemId, lostReportId: report.id),
    );
    result.fold(
      (failure) => emit(DeskLostItemHandoverHandOverFailureState(
          message: failure.toLocalizedMessage(),
          reports: reports,
          isLikelyOnly: isLikelyOnly)),
      (_) => emit(DeskLostItemHandoverHandOverSuccessState(report: report)),
    );
  }
}
