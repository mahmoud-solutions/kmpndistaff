import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../domain/usecases/search_compound_residents.dart';
import '../../../../helpers/residents_helpers.dart';
import 'residents_search_state.dart';

class ResidentsSearchCubit extends Cubit<ResidentsSearchState> {
  ResidentsSearchCubit(this.searchCompoundResidentsUseCase,
      {required this.compoundId})
      : super(const ResidentsSearchInitialState());

  final SearchCompoundResidents searchCompoundResidentsUseCase;
  final int compoundId;

  final TextEditingController searchController = TextEditingController();

  Future<void> getResidents() async {
    final filterIndex = state.filterIndex;
    if (!getIsSearchQueryReady(searchController.text)) {
      emit(ResidentsSearchNeedsMoreLettersState(filterIndex: filterIndex));
      return;
    }
    emit(ResidentsSearchLoadingState(filterIndex: filterIndex));
    final result = await searchCompoundResidentsUseCase(
      SearchCompoundResidentsParams(
          compoundId: compoundId, query: searchController.text.trim()),
    );
    result.fold(
      (failure) => emit(ResidentsSearchFailureState(
          message: failure.toLocalizedMessage(), filterIndex: filterIndex)),
      (rows) => emit(rows.isEmpty
          ? ResidentsSearchEmptyState(filterIndex: filterIndex)
          : ResidentsSearchSuccessState(rows: rows, filterIndex: filterIndex)),
    );
  }

  void selectFilter(int filterIndex) => emit(ResidentsSearchSuccessState(
      rows: state.rows, filterIndex: filterIndex));

  @override
  Future<void> close() {
    searchController.dispose();
    return super.close();
  }
}
