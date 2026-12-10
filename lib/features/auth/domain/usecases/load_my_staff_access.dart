import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/staff_access_entity.dart';
import '../entities/staff_membership_entity.dart';
import '../entities/staff_membership_status.dart';
import '../repositories/staff_access_repository.dart';

/// Right after sign-in (or at start-up with a saved session): which compound
/// and roles this staff member has, activating an invited account first.
///
/// Fails with `not_staff` when the person is not staff anywhere, and with
/// `account_suspended` when every staff account is suspended or removed.
class LoadMyStaffAccess extends UseCase<StaffAccessEntity, NoParams> {
  const LoadMyStaffAccess(this._repository);

  final StaffAccessRepository _repository;

  @override
  ResultFuture<StaffAccessEntity> call(NoParams params) async {
    final membershipsResult = await _repository.getMyStaffMemberships();
    final membershipsFailure = membershipsResult.getLeft().toNullable();
    if (membershipsFailure != null) return Left(membershipsFailure);
    final memberships = membershipsResult.getOrElse((_) => const []);

    final membership = _pickUsableMembership(memberships);
    if (membership == null) {
      return Left(_whyTheAppCannotBeUsed(memberships));
    }

    if (membership.status == StaffMembershipStatus.invited) {
      final activation =
          await _repository.activateMyStaffAccount(membership.compoundId);
      final activationFailure = activation.getLeft().toNullable();
      if (activationFailure != null) return Left(activationFailure);
    }

    final capabilitiesResult =
        await _repository.getMyCapabilities(membership.compoundId);
    final capabilitiesFailure = capabilitiesResult.getLeft().toNullable();
    if (capabilitiesFailure != null) return Left(capabilitiesFailure);

    // The name is only for the greetings: without it the app still works.
    final name = (await _repository.getMyName()).toNullable();
    return Right(StaffAccessEntity(
      compoundId: membership.compoundId,
      roles: membership.roles,
      capabilities: capabilitiesResult.getOrElse((_) => const {}),
      nameArabic: name?.arabic,
      nameEnglish: name?.english,
    ));
  }

  /// The first active account with roles, else the first invited one.
  static StaffMembershipEntity? _pickUsableMembership(
    List<StaffMembershipEntity> memberships,
  ) {
    final usable = [
      for (final membership in memberships)
        if (membership.status.canUseTheApp && membership.roles.isNotEmpty)
          membership,
    ];
    if (usable.isEmpty) return null;
    return usable.firstWhere(
      (membership) => membership.status == StaffMembershipStatus.active,
      orElse: () => usable.first,
    );
  }

  static Failure _whyTheAppCannotBeUsed(
    List<StaffMembershipEntity> memberships,
  ) {
    final isSuspended = memberships.any(
      (membership) => !membership.status.canUseTheApp,
    );
    return ForbiddenFailure(
      code: isSuspended ? 'account_suspended' : 'not_staff',
    );
  }
}
