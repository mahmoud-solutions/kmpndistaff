import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/staff_directory_entity.dart';
import '../repositories/admin_repository.dart';

class GetStaffDirectoryParams extends Equatable {
  const GetStaffDirectoryParams({
    required this.compoundId,
    this.group,
  });

  final int compoundId;
  final String? group;

  @override
  List<Object?> get props => [compoundId, group];
}

/// staff_list: all, security, maintenance or offices.
class GetStaffDirectory
    extends UseCase<List<StaffDirectoryEntity>, GetStaffDirectoryParams> {
  const GetStaffDirectory(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<List<StaffDirectoryEntity>> call(
          GetStaffDirectoryParams params) =>
      _repository.getStaff(compoundId: params.compoundId, group: params.group);
}
