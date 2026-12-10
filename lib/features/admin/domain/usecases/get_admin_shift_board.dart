import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/admin_backend_entities.dart';
import '../repositories/admin_repository.dart';

class GetAdminShiftBoardParams extends Equatable {
  const GetAdminShiftBoardParams({
    required this.compoundId,
    required this.date,
  });

  final int compoundId;
  final String date;

  @override
  List<Object?> get props => [compoundId, date];
}

/// admin_shift_board and unguarded_shifts.
class GetAdminShiftBoard
    extends UseCase<AdminShiftBoardEntity, GetAdminShiftBoardParams> {
  const GetAdminShiftBoard(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<AdminShiftBoardEntity> call(GetAdminShiftBoardParams params) =>
      _repository.getShiftBoard(
          compoundId: params.compoundId, date: params.date);
}
