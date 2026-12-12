import 'dart:io';

import 'package:uuid/uuid.dart';

import '../../../../core/media/voice_note.dart';
import '../../../../core/network/rpc_client.dart';
import '../../../../core/network/storage_files.dart';
import '../../domain/entities/break_kind.dart';
import '../../domain/entities/my_shift_entity.dart';
import '../../domain/entities/running_break_entity.dart';
import '../../domain/entities/shift_session_entity.dart';
import '../models/my_shift_model.dart';
import '../models/running_break_model.dart';
import '../models/shift_session_model.dart';

abstract interface class ShiftRemoteDataSource {
  Future<MyShiftEntity?> fetchMyCurrentShift(int compoundId);

  Future<ShiftSessionEntity> startMyShift(String scheduleId);

  Future<RunningBreakEntity> startMyBreak({
    required String sessionId,
    required BreakKind kind,
    String? reasonCode,
  });

  Future<void> endMyBreak(String breakId);

  Future<void> endMyShift({
    required String sessionId,
    String? note,
    int? compoundId,
    VoiceNote? voiceNote,
  });
}

/// Section W1-05 of the API guide (shifts and breaks).
class ShiftRemoteDataSourceImpl implements ShiftRemoteDataSource {
  ShiftRemoteDataSourceImpl(this._rpc, [this._storage]);

  final RpcClient _rpc;

  /// Needed only to upload the handover voice note.
  final StorageFiles? _storage;

  @override
  Future<MyShiftEntity?> fetchMyCurrentShift(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
      'my_current_shift',
      {'p_compound_id': compoundId},
    );
    return MyShiftModel.fromJsonOrNull(json);
  }

  @override
  Future<ShiftSessionEntity> startMyShift(String scheduleId) async {
    final row = await _rpc.callRpcFunctionReturningObject(
      'start_shift',
      {'p_schedule_id': scheduleId},
    );
    final session = ShiftSessionModel.fromJsonOrNull(row);
    if (session == null) {
      throw const FormatException('start_shift: no session returned');
    }
    return session;
  }

  @override
  Future<RunningBreakEntity> startMyBreak({
    required String sessionId,
    required BreakKind kind,
    String? reasonCode,
  }) async {
    final row = await _rpc.callRpcFunctionReturningObject('start_break', {
      'p_session_id': sessionId,
      'p_kind': kind.code,
      'p_reason_code': reasonCode,
    });
    if (row == null) {
      throw const FormatException('start_break: no break returned');
    }
    return RunningBreakModel.fromJson(row, askedKind: kind);
  }

  @override
  Future<void> endMyBreak(String breakId) =>
      _rpc.callRpcFunction('end_break', {'p_break_id': breakId});

  @override
  Future<void> endMyShift({
    required String sessionId,
    String? note,
    int? compoundId,
    VoiceNote? voiceNote,
  }) async {
    String? audioPath;
    if (voiceNote != null) {
      final storage = _storage;
      if (storage == null || compoundId == null) {
        throw StateError('endMyShift: cannot upload the voice note');
      }
      // handover-audio/{compound}/handover/{uuid}.m4a
      audioPath = await storage.upload(
        bucket: StorageFiles.handoverAudio,
        path: '$compoundId/handover/${const Uuid().v4()}.m4a',
        bytes: await File(voiceNote.filePath).readAsBytes(),
        contentType: 'audio/mp4',
      );
    }
    await _rpc.callRpcFunction('end_shift', {
      'p_session_id': sessionId,
      'p_note': note,
      'p_audio_path': audioPath,
      'p_audio_seconds': audioPath == null ? null : voiceNote!.seconds,
    });
  }
}
