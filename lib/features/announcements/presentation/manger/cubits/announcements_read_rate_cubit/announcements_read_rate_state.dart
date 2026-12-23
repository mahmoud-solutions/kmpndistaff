import '../../../../domain/entities/announcement_backend_entities.dart';

sealed class AnnouncementsReadRateState {
  const AnnouncementsReadRateState();
}

final class AnnouncementsReadRateInitialState
    extends AnnouncementsReadRateState {
  const AnnouncementsReadRateInitialState();
}

final class AnnouncementsReadRateLoadingState
    extends AnnouncementsReadRateState {
  const AnnouncementsReadRateLoadingState();
}

final class AnnouncementsReadRateSuccessState
    extends AnnouncementsReadRateState {
  const AnnouncementsReadRateSuccessState({required this.rows});

  final List<AnnouncementRowEntity> rows;
}

final class AnnouncementsReadRateEmptyState extends AnnouncementsReadRateState {
  const AnnouncementsReadRateEmptyState();
}

final class AnnouncementsReadRateFailureState
    extends AnnouncementsReadRateState {
  const AnnouncementsReadRateFailureState({required this.message});

  final String message;
}
