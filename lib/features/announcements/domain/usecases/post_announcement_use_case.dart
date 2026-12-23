import 'dart:typed_data';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/announcement_audience_entity.dart';
import '../repositories/announcements_repository.dart';

class PostAnnouncementParams {
  const PostAnnouncementParams({
    required this.compoundId,
    required this.typeCode,
    required this.subject,
    required this.body,
    required this.audience,
    this.sendAt,
    this.photoBytes,
  });

  final int compoundId;
  final String typeCode;
  final String subject;
  final String body;
  final AnnouncementAudienceEntity audience;
  final DateTime? sendAt;
  final Uint8List? photoBytes;
}

class PostAnnouncementUseCase extends UseCase<void, PostAnnouncementParams> {
  const PostAnnouncementUseCase(this.announcementsRepository);

  final AnnouncementsRepository announcementsRepository;

  @override
  ResultVoid call(PostAnnouncementParams params) =>
      announcementsRepository.postAnnouncement(
        compoundId: params.compoundId,
        typeCode: params.typeCode,
        subject: params.subject,
        body: params.body,
        audience: params.audience,
        sendAt: params.sendAt,
        photoBytes: params.photoBytes,
      );
}
