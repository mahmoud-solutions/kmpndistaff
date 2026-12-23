import 'dart:typed_data';

import '../../../../domain/entities/announcement_audience_entity.dart';

sealed class AnnouncementsNewState {
  const AnnouncementsNewState({
    required this.typeCode,
    required this.audience,
    required this.whenKind,
    this.sendAt,
    this.photoBytes,
  });

  final String typeCode;
  final AnnouncementAudienceEntity audience;
  final String whenKind;
  final DateTime? sendAt;
  final Uint8List? photoBytes;
}

final class AnnouncementsNewInitialState extends AnnouncementsNewState {
  const AnnouncementsNewInitialState({
    required super.typeCode,
    required super.audience,
    required super.whenKind,
    super.sendAt,
    super.photoBytes,
  });
}

final class AnnouncementsNewLoadingState extends AnnouncementsNewState {
  const AnnouncementsNewLoadingState({
    required super.typeCode,
    required super.audience,
    required super.whenKind,
    super.sendAt,
    super.photoBytes,
  });
}

final class AnnouncementsNewSuccessState extends AnnouncementsNewState {
  const AnnouncementsNewSuccessState({
    required super.typeCode,
    required super.audience,
    required super.whenKind,
    super.sendAt,
    super.photoBytes,
  });

  bool get isScheduled => sendAt != null;
}

final class AnnouncementsNewFailureState extends AnnouncementsNewState {
  const AnnouncementsNewFailureState({
    required this.message,
    required super.typeCode,
    required super.audience,
    required super.whenKind,
    super.sendAt,
    super.photoBytes,
  });

  final String message;
}
