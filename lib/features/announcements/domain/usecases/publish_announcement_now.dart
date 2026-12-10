import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/announcements_repository.dart';

/// publish_now for a draft or scheduled announcement.
class PublishAnnouncementNow extends UseCase<void, int> {
  const PublishAnnouncementNow(this._repository);

  final AnnouncementsRepository _repository;

  @override
  ResultVoid call(int params) => _repository.publishNow(params);
}
