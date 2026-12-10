import '../../../../core/utils/json_x.dart';
import '../../domain/entities/break_kind.dart';
import '../../domain/entities/running_break_entity.dart';

/// A row of `ops.breaks` returned by `start_break`.
abstract final class RunningBreakModel {
  static RunningBreakEntity fromJson(DataMap json, {BreakKind? askedKind}) {
    final breakId =
        json.readStringOrNull('id') ?? json.readStringOrNull('break_id');
    if (breakId == null) {
      throw const FormatException('start_break: the break has no id');
    }
    return RunningBreakEntity(
      breakId: breakId,
      kind: BreakKind.fromCodeOrNull(json.readStringOrNull('kind')) ??
          askedKind ??
          BreakKind.rest,
      startedAt: json.readLocalDateTimeOrNull('started_at'),
      endsAt: json.readLocalDateTimeOrNull('ends_at'),
    );
  }
}
