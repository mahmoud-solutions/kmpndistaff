import '../../../../core/utils/json_x.dart';
import '../../domain/entities/my_shift_entity.dart';
import '../../domain/entities/previous_shift_handover_entity.dart';
import '../../domain/entities/shift_period.dart';
import 'shift_session_model.dart';

/// The jsonb of `my_current_shift(p_compound_id)`.
///
/// The API guide lists its content (the schedule row with id, period,
/// starts_at, ends_at and post; any running session; the handover note and
/// the person handing over) but not the exact key names, so this reader
/// accepts the schedule either nested under `schedule` or at the top level,
/// and the common spellings of the other keys. Everything that is not the
/// schedule id or its times is optional.
abstract final class MyShiftModel {
  /// Null when nothing is scheduled (null or empty jsonb).
  static MyShiftEntity? fromJsonOrNull(DataMap? json) {
    if (json == null || json.isEmpty) return null;
    final schedule = json.readMapOrNull('schedule') ?? json;
    final scheduleId = _firstString(schedule, const ['id', 'schedule_id']) ??
        _firstString(json, const ['schedule_id']);
    final startsAt = _firstDate(schedule, const ['starts_at', 'start_at']);
    final endsAt = _firstDate(schedule, const ['ends_at', 'end_at']);
    if (scheduleId == null || startsAt == null || endsAt == null) {
      return null;
    }
    return MyShiftEntity(
      scheduleId: scheduleId,
      startsAt: startsAt,
      endsAt: endsAt,
      period: ShiftPeriod.fromCodeOrNull(
        _firstString(schedule, const ['period']),
      ),
      postName: _postName(schedule) ?? _postName(json),
      gateId: _gateId(schedule) ?? _gateId(json),
      session: ShiftSessionModel.fromJsonOrNull(
        json.readMapOrNull('session') ??
            json.readMapOrNull('running_session') ??
            json.readMapOrNull('current_session'),
      ),
      previousHandover: _previousHandover(json),
    );
  }

  static String? _postName(DataMap json) {
    final post = json.readMapOrNull('post');
    if (post != null) {
      return _firstString(post,
          const ['name_a', 'name', 'name_ar', 'name_e', 'label', 'title']);
    }
    return _firstString(json, const ['post_name', 'post']);
  }

  static int? _gateId(DataMap json) =>
      json.readMapOrNull('post')?.readIntOrNull('gate_id') ??
      json.readIntOrNull('gate_id');

  static PreviousShiftHandoverEntity? _previousHandover(DataMap json) {
    final nested = json.readMapOrNull('handover') ??
        json.readMapOrNull('previous_handover') ??
        json.readMapOrNull('previous_session');
    final source = nested ?? json;
    final handedOverBy = source.readMapOrNull('handed_over_by') ??
        source.readMapOrNull('from') ??
        source.readMapOrNull('handover_by');
    final handover = PreviousShiftHandoverEntity(
      fromName: handedOverBy != null
          ? _firstString(handedOverBy, const ['full_name', 'name'])
          : _firstString(source, const [
              'handed_over_by_name',
              'handover_by_name',
              'from_name',
              'handed_over_by',
            ]),
      note: nested != null
          ? _firstString(nested, const ['note', 'handover_note'])
          : _firstString(json, const ['handover_note', 'previous_note']),
      handedOverAt: _firstDate(
        source,
        nested != null
            ? const ['ended_at', 'handed_over_at', 'at']
            : const ['handed_over_at', 'previous_ended_at'],
      ),
      period: ShiftPeriod.fromCodeOrNull(
        nested != null ? _firstString(nested, const ['period']) : null,
      ),
      audioPath: nested?.readStringOrNull('audio_path'),
      audioSeconds: nested?.readIntOrNull('audio_seconds'),
    );
    final isEmpty = handover.fromName == null &&
        !handover.hasNote &&
        !handover.hasVoiceNote &&
        handover.handedOverAt == null;
    return isEmpty ? null : handover;
  }

  static String? _firstString(DataMap json, List<String> keys) {
    for (final key in keys) {
      if (json[key] is Map || json[key] is List) continue;
      final value = json.readStringOrNull(key);
      if (value != null) return value;
    }
    return null;
  }

  static DateTime? _firstDate(DataMap json, List<String> keys) {
    for (final key in keys) {
      final value = json.readLocalDateTimeOrNull(key);
      if (value != null) return value;
    }
    return null;
  }
}
