import '../../../../core/utils/json_x.dart';
import '../../domain/entities/shift_session_entity.dart';

/// A row of `ops.shift_sessions` (from `start_shift`, or inside
/// `my_current_shift`).
abstract final class ShiftSessionModel {
  /// Null when the row has no id.
  static ShiftSessionEntity? fromJsonOrNull(DataMap? json) {
    if (json == null) return null;
    final sessionId =
        json.readStringOrNull('id') ?? json.readStringOrNull('session_id');
    if (sessionId == null) return null;
    return ShiftSessionEntity(
      sessionId: sessionId,
      startedAt: json.readLocalDateTimeOrNull('started_at'),
      endedAt: json.readLocalDateTimeOrNull('ended_at'),
    );
  }
}
