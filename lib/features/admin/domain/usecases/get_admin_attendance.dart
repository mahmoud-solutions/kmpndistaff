import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/admin_backend_entities.dart';
import '../repositories/admin_repository.dart';

class GetAdminAttendanceParams extends Equatable {
  const GetAdminAttendanceParams({
    required this.compoundId,
    required this.date,
  });

  final int compoundId;
  final String date;

  @override
  List<Object?> get props => [compoundId, date];
}

/// attendance joined with staff_list.
class GetAdminAttendance
    extends UseCase<List<AdminAttendanceRowEntity>, GetAdminAttendanceParams> {
  const GetAdminAttendance(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<List<AdminAttendanceRowEntity>> call(
          GetAdminAttendanceParams params) =>
      _repository.getAttendance(
          compoundId: params.compoundId, date: params.date);
}
