import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/announcements_repository.dart';

class CountAnnouncementAudienceParams extends Equatable {
  const CountAnnouncementAudienceParams({
    required this.compoundId,
    required this.audienceKind,
    this.audienceId,
  });

  final int compoundId;
  final String audienceKind;
  final int? audienceId;

  @override
  List<Object?> get props => [compoundId, audienceKind, audienceId];
}

/// audience_count for all, zone, building, owners or tenants.
class CountAnnouncementAudience
    extends UseCase<int, CountAnnouncementAudienceParams> {
  const CountAnnouncementAudience(this._repository);

  final AnnouncementsRepository _repository;

  @override
  ResultFuture<int> call(CountAnnouncementAudienceParams params) =>
      _repository.countAudience(
          compoundId: params.compoundId,
          audienceKind: params.audienceKind,
          audienceId: params.audienceId);
}
