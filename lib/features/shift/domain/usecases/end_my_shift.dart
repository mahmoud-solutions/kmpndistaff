import 'package:equatable/equatable.dart';

import '../../../../core/media/voice_note.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/shift_repository.dart';

class EndMyShiftParams extends Equatable {
  const EndMyShiftParams({
    required this.sessionId,
    this.note,
    this.compoundId,
    this.voiceNote,
  });

  final String sessionId;

  /// Optional note for the next person on the same post.
  final String? note;

  /// The compound the voice note is stored under.
  final int? compoundId;

  /// Optional recorded voice note for the next person.
  final VoiceNote? voiceNote;

  @override
  List<Object?> get props => [sessionId, note, compoundId, voiceNote];
}

/// Closes the shift and hands over. Fails with `already_ended` when it was
/// already handed over.
class EndMyShift extends UseCase<void, EndMyShiftParams> {
  const EndMyShift(this._repository);

  final ShiftRepository _repository;

  @override
  ResultVoid call(EndMyShiftParams params) {
    final note = params.note?.trim();
    return _repository.endMyShift(
      sessionId: params.sessionId,
      note: note == null || note.isEmpty ? null : note,
      compoundId: params.compoundId,
      voiceNote: params.voiceNote,
    );
  }
}
