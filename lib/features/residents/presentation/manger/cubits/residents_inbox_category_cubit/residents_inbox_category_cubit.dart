import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../domain/usecases/decide_household_member.dart';
import '../../../../domain/usecases/get_residents_inbox.dart';
import '../../../../helpers/residents_helpers.dart';
import 'residents_inbox_category_state.dart';

class ResidentsInboxCategoryCubit extends Cubit<ResidentsInboxCategoryState> {
  ResidentsInboxCategoryCubit(
    this.getResidentsInboxUseCase,
    this.putHouseholdMemberDecisionUseCase, {
    required this.compoundId,
    required this.kind,
  }) : super(const ResidentsInboxCategoryInitialState());

  final GetResidentsInbox getResidentsInboxUseCase;
  final DecideHouseholdMember putHouseholdMemberDecisionUseCase;
  final int compoundId;
  final String kind;

  Future<void> getRows() async {
    emit(const ResidentsInboxCategoryLoadingState());
    final result = await getResidentsInboxUseCase(compoundId);
    result.fold(
      (failure) => emit(ResidentsInboxCategoryFailureState(
          message: failure.toLocalizedMessage())),
      (rows) {
        final kindRows = getInboxRowsOfKind(rows, kind);
        emit(kindRows.isEmpty
            ? const ResidentsInboxCategoryEmptyState()
            : ResidentsInboxCategorySuccessState(rows: kindRows));
      },
    );
  }

  Future<void> putHouseholdMemberDecision(
      {required String invitationId, required bool isApproved}) async {
    final rows = state.rows;
    final result = await putHouseholdMemberDecisionUseCase(
      DecideHouseholdMemberParams(
          invitationId: invitationId, approve: isApproved, reason: null),
    );
    result.fold(
      (failure) => emit(ResidentsInboxCategoryDecisionFailureState(
          message: failure.toLocalizedMessage(), rows: rows)),
      (_) => emit(ResidentsInboxCategoryDecisionSuccessState(
          isApproved: isApproved, rows: rows)),
    );
  }
}
