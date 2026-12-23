import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../../auth/presentation/staff_compound.dart';
import '../../../../domain/usecases/get_finance_registrations_use_case.dart';
import 'finance_registrations_state.dart';

class FinanceRegistrationsCubit extends Cubit<FinanceRegistrationsState> {
  FinanceRegistrationsCubit(this.getFinanceRegistrationsUseCase)
      : super(const FinanceRegistrationsInitialState());

  final GetFinanceRegistrationsUseCase getFinanceRegistrationsUseCase;

  Future<void> getRegistrations() async {
    if (state is! FinanceRegistrationsSuccessState) {
      emit(const FinanceRegistrationsLoadingState());
    }
    final result =
        await StaffCompound.run(getFinanceRegistrationsUseCase.call);
    result.fold(
      (failure) => emit(
          FinanceRegistrationsFailureState(message: failure.toLocalizedMessage())),
      (rows) => emit(rows.isEmpty
          ? const FinanceRegistrationsEmptyState()
          : FinanceRegistrationsSuccessState(rows: rows)),
    );
  }
}
