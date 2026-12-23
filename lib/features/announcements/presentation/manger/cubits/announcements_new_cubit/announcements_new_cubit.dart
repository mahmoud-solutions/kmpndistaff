import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../../auth/presentation/staff_compound.dart';
import '../../../../domain/entities/announcement_audience_entity.dart';
import '../../../../domain/usecases/post_announcement_use_case.dart';
import '../../../../helpers/announcements_helpers.dart';
import 'announcements_new_state.dart';

class AnnouncementsNewCubit extends Cubit<AnnouncementsNewState> {
  AnnouncementsNewCubit(this.postAnnouncementUseCase)
      : super(AnnouncementsNewInitialState(
          typeCode: announcementTypeCodes.first,
          audience: getAllResidentsAudience(),
          whenKind: announcementWhenKinds.first,
        ));

  final PostAnnouncementUseCase postAnnouncementUseCase;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController bodyController = TextEditingController();

  void selectType(String typeCode) => emit(AnnouncementsNewInitialState(
        typeCode: typeCode,
        audience: state.audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
        photoBytes: state.photoBytes,
      ));

  void putPhoto(Uint8List photoBytes) => emit(AnnouncementsNewInitialState(
        typeCode: state.typeCode,
        audience: state.audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
        photoBytes: photoBytes,
      ));

  void deletePhoto() => emit(AnnouncementsNewInitialState(
        typeCode: state.typeCode,
        audience: state.audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
      ));

  void putAudience(AnnouncementAudienceEntity audience) =>
      emit(AnnouncementsNewInitialState(
        typeCode: state.typeCode,
        audience: audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
        photoBytes: state.photoBytes,
      ));

  void putWhen({required String whenKind, DateTime? sendAt}) =>
      emit(AnnouncementsNewInitialState(
        typeCode: state.typeCode,
        audience: state.audience,
        whenKind: whenKind,
        sendAt: whenKind == 'now' ? null : sendAt,
        photoBytes: state.photoBytes,
      ));

  Future<void> postAnnouncement() async {
    final missingFieldMessage = getAnnouncementMissingFieldMessage(
      title: titleController.text,
      body: bodyController.text,
      sendAt: state.sendAt,
      now: DateTime.now(),
    );
    if (missingFieldMessage != null) {
      emit(AnnouncementsNewFailureState(
        message: missingFieldMessage,
        typeCode: state.typeCode,
        audience: state.audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
        photoBytes: state.photoBytes,
      ));
      return;
    }
    emit(AnnouncementsNewLoadingState(
      typeCode: state.typeCode,
      audience: state.audience,
      whenKind: state.whenKind,
      sendAt: state.sendAt,
      photoBytes: state.photoBytes,
    ));
    final result = await StaffCompound.run(
      (compoundId) => postAnnouncementUseCase(PostAnnouncementParams(
        compoundId: compoundId,
        typeCode: state.typeCode,
        subject: titleController.text,
        body: bodyController.text,
        audience: state.audience,
        sendAt: state.sendAt,
        photoBytes: state.photoBytes,
      )),
    );
    result.fold(
      (failure) => emit(AnnouncementsNewFailureState(
        message: failure.toLocalizedMessage(),
        typeCode: state.typeCode,
        audience: state.audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
        photoBytes: state.photoBytes,
      )),
      (_) => emit(AnnouncementsNewSuccessState(
        typeCode: state.typeCode,
        audience: state.audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
        photoBytes: state.photoBytes,
      )),
    );
  }

  @override
  Future<void> close() {
    titleController.dispose();
    bodyController.dispose();
    return super.close();
  }
}
