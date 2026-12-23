import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/finance_repository.dart';

class PostFinanceBillReminderUseCase extends UseCase<void, String> {
  const PostFinanceBillReminderUseCase(this.financeRepository);

  final FinanceRepository financeRepository;

  @override
  ResultFuture<void> call(String params) => financeRepository.postBillReminder(params);
}
