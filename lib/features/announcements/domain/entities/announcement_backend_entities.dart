import 'package:equatable/equatable.dart';

/// `announcements_home`.
class AnnouncementsHomeEntity extends Equatable {
  const AnnouncementsHomeEntity({
    this.scheduledCount = 0,
    this.readRate = 0,
    this.nextId,
    this.nextSubject,
    this.nextSendAt,
    this.nextRecipients,
    this.publishedCount = 0, //
    this.recentPublished = const [], //
  });

  final int scheduledCount;

  /// Percent.
  final int readRate;
  final int? nextId;
  final String? nextSubject;
  final DateTime? nextSendAt;
  final int? nextRecipients;
  final int publishedCount; //
  final List<AnnouncementRowEntity> recentPublished; //

  @override
  List<Object?> get props => //
      [scheduledCount, readRate, nextId, publishedCount, recentPublished]; //
}

/// The filters of `announcements_list`.
enum AnnouncementsFilter {
  published('published'),
  scheduled('scheduled'),
  drafts('drafts');

  const AnnouncementsFilter(this.code);

  final String code;
}

/// A row of `announcements_list`.
class AnnouncementRowEntity extends Equatable {
  const AnnouncementRowEntity({
    required this.id,
    required this.typeCode,
    required this.subject,
    this.status,
    this.sendAt,
    this.publishedAt,
    this.recipientCount = 0,
    this.readRate = 0,
    this.readCount = 0, //
  });

  final int id;

  /// alert, event, maintenance or general.
  final String typeCode;
  final String subject;
  final String? status;
  final DateTime? sendAt;
  final DateTime? publishedAt;
  final int recipientCount;
  final int readRate;
  final int readCount; //

  @override
  List<Object?> get props => [id, status, readRate];
}

class AnnouncementZoneEntity extends Equatable {
  const AnnouncementZoneEntity({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.compoundId,
  });

  final int id;
  final String nameEn;
  final String nameAr;
  final int compoundId;

  String displayName(String languageCode) => languageCode == 'en'
      ? (nameEn.isNotEmpty ? nameEn : nameAr)
      : (nameAr.isNotEmpty ? nameAr : nameEn);

  @override
  List<Object?> get props => [id, nameEn, nameAr, compoundId];
}
