import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/announcement_backend_entities.dart';
import '../repositories/announcements_repository.dart';

class GetAnnouncementsParams extends Equatable {
  const GetAnnouncementsParams({
    required this.compoundId,
    required this.filter,
  });

  final int compoundId;
  final AnnouncementsFilter filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// announcements_list: published, scheduled or drafts.
class GetAnnouncements
    extends UseCase<List<AnnouncementRowEntity>, GetAnnouncementsParams> {
  const GetAnnouncements(this._repository);

  final AnnouncementsRepository _repository;

  @override
  ResultFuture<List<AnnouncementRowEntity>> call(
          GetAnnouncementsParams params) =>
      _repository.getList(compoundId: params.compoundId, filter: params.filter);
}
