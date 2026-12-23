import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../domain/usecases/get_announcement_detail_use_case.dart';
import '../../../../domain/usecases/put_announcement_published_use_case.dart';
import 'announcements_detail_state.dart';

class AnnouncementsDetailCubit extends Cubit<AnnouncementsDetailState> {
  AnnouncementsDetailCubit(
    this.getAnnouncementDetailUseCase,
    this.putAnnouncementPublishedUseCase, {
    required this.announcementId,
  }) : super(const AnnouncementsDetailInitialState());

  final GetAnnouncementDetailUseCase getAnnouncementDetailUseCase;
  final PutAnnouncementPublishedUseCase putAnnouncementPublishedUseCase;
  final int announcementId;

  Future<void> getDetail() async {
    if (state.detail == null) emit(const AnnouncementsDetailLoadingState());
    final result = await getAnnouncementDetailUseCase(announcementId);
    result.fold(
      (failure) => emit(AnnouncementsDetailFailureState(
          message: failure.toLocalizedMessage())),
      (detail) => emit(AnnouncementsDetailSuccessState(detail: detail)),
    );
  }

  Future<void> putPublished() async {
    emit(AnnouncementsDetailPublishLoadingState(detail: state.detail));
    final result = await putAnnouncementPublishedUseCase(announcementId);
    result.fold(
      (failure) => emit(AnnouncementsDetailPublishFailureState(
          message: failure.toLocalizedMessage(), detail: state.detail)),
      (_) =>
          emit(AnnouncementsDetailPublishSuccessState(detail: state.detail)),
    );
  }
}
