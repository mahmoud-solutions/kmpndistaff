import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/break_kind.dart';
import '../../domain/entities/running_break_entity.dart';

/// Remembers the running break on the phone. `my_current_shift` does not
/// return it, and its id is needed to end it after the app was closed.
abstract interface class ShiftLocalDataSource {
  Future<RunningBreakEntity?> readRunningBreakOfSession(String sessionId);

  Future<void> saveRunningBreak({
    required String sessionId,
    required RunningBreakEntity runningBreak,
  });

  Future<void> forgetRunningBreak();
}

class ShiftLocalDataSourceImpl implements ShiftLocalDataSource {
  static const String _key = 'shift.running_break';

  @override
  Future<RunningBreakEntity?> readRunningBreakOfSession(
    String sessionId,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map || json['session_id'] != sessionId) return null;
      final breakId = json['id'];
      final kind = BreakKind.fromCodeOrNull(json['kind']?.toString());
      if (breakId is! String || kind == null) return null;
      return RunningBreakEntity(
        breakId: breakId,
        kind: kind,
        startedAt: _readDate(json['started_at']),
        endsAt: _readDate(json['ends_at']),
      );
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> saveRunningBreak({
    required String sessionId,
    required RunningBreakEntity runningBreak,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'session_id': sessionId,
        'id': runningBreak.breakId,
        'kind': runningBreak.kind.code,
        'started_at': runningBreak.startedAt?.toUtc().toIso8601String(),
        'ends_at': runningBreak.endsAt?.toUtc().toIso8601String(),
      }),
    );
  }

  @override
  Future<void> forgetRunningBreak() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static DateTime? _readDate(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;
}
