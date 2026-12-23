import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../../auth/presentation/staff_compound.dart';
import '../../../../domain/entities/announcement_backend_entities.dart';
import '../../../../domain/usecases/get_announcements.dart';
import 'announcements_read_rate_state.dart';

class AnnouncementsReadRateCubit extends Cubit<AnnouncementsReadRateState> {
  AnnouncementsReadRateCubit(this.getAnnouncements)
      : super(const AnnouncementsReadRateInitialState());

  final GetAnnouncements getAnnouncements;

  Future<void> getPublishedAnnouncements() async {
    if (state is! AnnouncementsReadRateSuccessState) {
      emit(const AnnouncementsReadRateLoadingState());
    }
    final result = await StaffCompound.run(
      (compoundId) => getAnnouncements(GetAnnouncementsParams(
          compoundId: compoundId, filter: AnnouncementsFilter.published)),
    );
    result.fold(
      (failure) => emit(AnnouncementsReadRateFailureState(
          message: failure.toLocalizedMessage())),
      (rows) => emit(rows.isEmpty
          ? const AnnouncementsReadRateEmptyState()
          : AnnouncementsReadRateSuccessState(rows: rows)),
    );
  }
}
