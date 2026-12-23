import '../../../../domain/entities/announcement_detail_entity.dart';

sealed class AnnouncementsDetailState {
  const AnnouncementsDetailState({this.detail});

  final AnnouncementDetailEntity? detail;
}

final class AnnouncementsDetailInitialState extends AnnouncementsDetailState {
  const AnnouncementsDetailInitialState();
}

final class AnnouncementsDetailLoadingState extends AnnouncementsDetailState {
  const AnnouncementsDetailLoadingState();
}

final class AnnouncementsDetailSuccessState extends AnnouncementsDetailState {
  const AnnouncementsDetailSuccessState({required super.detail});
}

final class AnnouncementsDetailFailureState extends AnnouncementsDetailState {
  const AnnouncementsDetailFailureState({required this.message});

  final String message;
}

final class AnnouncementsDetailPublishLoadingState
    extends AnnouncementsDetailState {
  const AnnouncementsDetailPublishLoadingState({required super.detail});
}

final class AnnouncementsDetailPublishSuccessState
    extends AnnouncementsDetailState {
  const AnnouncementsDetailPublishSuccessState({required super.detail});
}

final class AnnouncementsDetailPublishFailureState
    extends AnnouncementsDetailState {
  const AnnouncementsDetailPublishFailureState(
      {required this.message, required super.detail});

  final String message;
}
