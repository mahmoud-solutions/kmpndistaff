import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class SignOutStaff extends UseCase<void, NoParams> {
  const SignOutStaff(this._repository);

  final AuthRepository _repository;

  @override
  ResultVoid call(NoParams params) => _repository.signOutCurrentStaff();
}
