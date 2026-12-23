import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_registration_row_entity.dart';
import '../repositories/finance_repository.dart';

class GetFinanceRegistrationsUseCase extends UseCase<List<FinanceRegistrationRowEntity>, int> {
  const GetFinanceRegistrationsUseCase(this.financeRepository);

  final FinanceRepository financeRepository;

  @override
  ResultFuture<List<FinanceRegistrationRowEntity>> call(int params) => financeRepository.getRegistrations(params);
}
