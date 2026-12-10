import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class VerifyStaffSignInCode extends UseCase<void, VerifyStaffSignInCodeParams> {
  const VerifyStaffSignInCode(this._repository);

  final AuthRepository _repository;

  @override
  ResultVoid call(VerifyStaffSignInCodeParams params) =>
      _repository.verifySignInCodeAndStartSession(
        phone: params.phone,
        code: params.code,
      );
}

class VerifyStaffSignInCodeParams extends Equatable {
  const VerifyStaffSignInCodeParams({required this.phone, required this.code});

  final String phone;
  final String code;

  @override
  List<Object?> get props => [phone, code];
}
