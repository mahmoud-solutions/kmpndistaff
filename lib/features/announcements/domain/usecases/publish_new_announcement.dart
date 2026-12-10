import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/announcements_repository.dart';

class PublishNewAnnouncementParams extends Equatable {
  const PublishNewAnnouncementParams({
    required this.compoundId,
    required this.typeCode,
    required this.subject,
    required this.body,
    required this.audienceKind,
    this.audienceId,
    this.sendAt,
  });

  final int compoundId;
  final String typeCode;
  final String subject;
  final String body;
  final String audienceKind;
  final int? audienceId;
  final DateTime? sendAt;

  @override
  List<Object?> get props =>
      [compoundId, typeCode, subject, body, audienceKind, audienceId, sendAt];
}

/// save_announcement as a draft, then publish_announcement or schedule_announcement.
class PublishNewAnnouncement
    extends UseCase<void, PublishNewAnnouncementParams> {
  const PublishNewAnnouncement(this._repository);

  final AnnouncementsRepository _repository;

  @override
  ResultVoid call(PublishNewAnnouncementParams params) =>
      _repository.publishNew(
          compoundId: params.compoundId,
          typeCode: params.typeCode,
          subject: params.subject,
          body: params.body,
          audienceKind: params.audienceKind,
          audienceId: params.audienceId,
          sendAt: params.sendAt);
}
