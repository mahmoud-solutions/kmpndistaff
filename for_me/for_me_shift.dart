import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart' show StringTranslateExtension;
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/errors/failure_message.dart';
import 'package:kmpndi_staff/core/errors/failures.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/media/voice_note.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/network/storage_files.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/roles/staff_role.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_dark_card.dart';
import 'package:kmpndi_staff/core/widgets/app_empty_state.dart';
import 'package:kmpndi_staff/core/widgets/app_fact_data.dart';
import 'package:kmpndi_staff/core/widgets/app_fact_list.dart';
import 'package:kmpndi_staff/core/widgets/app_icon_circle.dart';
import 'package:kmpndi_staff/core/widgets/app_letter_avatar.dart';
import 'package:kmpndi_staff/core/widgets/app_loading_spinner.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_note_field.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selection_card.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_voice_note.dart';
import 'package:kmpndi_staff/features/auth/presentation/cubit/staff_session_cubit.dart';
import 'package:kmpndi_staff/features/auth/presentation/cubit/staff_session_state.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';

/// Everything the Shift feature needs, created on first use. Call after
/// registerAuthFeature (the shift belongs to the signed-in session).
void registerShiftFeature() {
  serviceLocator
    // data
    ..registerLazySingleton<ShiftRemoteDataSource>(
      () => ShiftRemoteDataSourceImpl(
        serviceLocator<RpcClient>(),
        serviceLocator<StorageFiles>(),
      ),
    )
    ..registerLazySingleton<ShiftLocalDataSource>(ShiftLocalDataSourceImpl.new)
    ..registerLazySingleton<ShiftRepository>(
      () => ShiftRepositoryImpl(
        serviceLocator<ShiftRemoteDataSource>(),
        serviceLocator<ShiftLocalDataSource>(),
      ),
    )
    // domain
    ..registerLazySingleton(
      () => GetMyCurrentShift(serviceLocator<ShiftRepository>()),
    )
    ..registerLazySingleton(
      () => GetMyRunningBreak(serviceLocator<ShiftRepository>()),
    )
    ..registerLazySingleton(
      () => StartMyShift(serviceLocator<ShiftRepository>()),
    )
    ..registerLazySingleton(
      () => StartMyBreak(serviceLocator<ShiftRepository>()),
    )
    ..registerLazySingleton(() => EndMyBreak(serviceLocator<ShiftRepository>()))
    ..registerLazySingleton(() => EndMyShift(serviceLocator<ShiftRepository>()))
    // presentation: one shift for the whole app
    ..registerLazySingleton(
      () => MyShiftCubit(
        serviceLocator<StaffSessionCubit>(),
        serviceLocator<GetMyCurrentShift>(),
        serviceLocator<GetMyRunningBreak>(),
        serviceLocator<StartMyShift>(),
        serviceLocator<StartMyBreak>(),
        serviceLocator<EndMyBreak>(),
        serviceLocator<EndMyShift>(),
      ),
    );
}

/// The break types the server accepts (`start_break.p_kind`).
///
/// [defaultMinutes] mirrors the `break_minutes` setting (prayer 15, food 30,
/// rest 15). It is only used to show the expected end before the break
/// starts; once started, the server's `ends_at` is shown instead.
/// `tech_pause` is the technicians' pause and needs a reason code.
enum BreakKind {
  prayer('prayer', 15),
  food('food', 30),
  rest('rest', 15),
  techPause('tech_pause', 30);

  const BreakKind(this.code, this.defaultMinutes);

  final String code;
  final int defaultMinutes;

  /// The kinds offered on the break screen, in the order of the design.
  static const List<BreakKind> selectableOnBreakScreen = [prayer, food, rest];

  static BreakKind? fromCodeOrNull(String? value) {
    for (final kind in BreakKind.values) {
      if (kind.code == value) return kind;
    }
    return null;
  }
}

class BreakTypeEntity {
  const BreakTypeEntity({
    required this.icon,
    required this.title,
    required this.length,
    required this.startLabel,
    required this.endsAt,
  });

  final IconData icon;
  final String title;
  final String length;
  final String startLabel;
  final String endsAt;
}

/// The staff member's shift covering now, or the next one today
/// (`my_current_shift`).
class MyShiftEntity extends Equatable {
  const MyShiftEntity({
    required this.scheduleId,
    required this.startsAt,
    required this.endsAt,
    this.period,
    this.postName,
    this.gateId,
    this.session,
    this.previousHandover,
  });

  /// Needed by `start_shift`.
  final String scheduleId;
  final DateTime startsAt;
  final DateTime endsAt;
  final ShiftPeriod? period;

  /// For example «البوابة الرئيسية».
  final String? postName;

  /// The gate of the post, for gate roles (`gate_id` in the gate calls).
  final int? gateId;

  /// Null until the shift is started.
  final ShiftSessionEntity? session;
  final PreviousShiftHandoverEntity? previousHandover;

  bool get isStarted => session != null;
  bool get isRunning => session?.isRunning ?? false;
  bool get isHandedOver => session != null && !session!.isRunning;

  /// `start_shift` is allowed from 30 minutes before the start.
  DateTime get earliestStartAt =>
      startsAt.subtract(const Duration(minutes: 30));

  MyShiftEntity copyWithSession(ShiftSessionEntity newSession) => MyShiftEntity(
        scheduleId: scheduleId,
        startsAt: startsAt,
        endsAt: endsAt,
        period: period,
        postName: postName,
        gateId: gateId,
        session: newSession,
        previousHandover: previousHandover,
      );

  @override
  List<Object?> get props => [
        scheduleId,
        startsAt,
        endsAt,
        period,
        postName,
        gateId,
        session,
        previousHandover,
      ];
}

/// What the person before on the same post left: their name, the note and
/// when they handed over. Every field may be missing.
class PreviousShiftHandoverEntity extends Equatable {
  const PreviousShiftHandoverEntity({
    this.fromName,
    this.note,
    this.handedOverAt,
    this.period,
    this.audioPath,
    this.audioSeconds,
  });

  final String? fromName;
  final String? note;
  final DateTime? handedOverAt;
  final ShiftPeriod? period;

  /// The voice note in the handover-audio bucket, if one was recorded.
  final String? audioPath;
  final int? audioSeconds;

  bool get hasVoiceNote => audioPath != null && audioPath!.isNotEmpty;

  bool get hasNote => note != null && note!.trim().isNotEmpty;

  @override
  List<Object?> get props =>
      [fromName, note, handedOverAt, period, audioPath, audioSeconds];
}

/// A break in progress (`ops.breaks`). While it runs the staff member is
/// off duty: the gate cannot admit anyone.
class RunningBreakEntity extends Equatable {
  const RunningBreakEntity({
    required this.breakId,
    required this.kind,
    this.startedAt,
    this.endsAt,
  });

  final String breakId;
  final BreakKind kind;
  final DateTime? startedAt;
  final DateTime? endsAt;

  @override
  List<Object?> get props => [breakId, kind, startedAt, endsAt];
}

class ShiftFactEntity {
  const ShiftFactEntity({required this.number, required this.words});

  final String number;
  final String words;
}

class ShiftHandoverEntity {
  const ShiftHandoverEntity({
    required this.fromLetter,
    required this.fromName,
    required this.shiftName,
    required this.handedOverAt,
    required this.note,
    this.audioPath,
    this.audioSeconds,
  });

  final String fromLetter;
  final String fromName;
  final String shiftName;
  final String handedOverAt;
  final String note;

  /// The voice note left by the person before, if any.
  final String? audioPath;
  final int? audioSeconds;
}

class ShiftHandoverItemEntity {
  const ShiftHandoverItemEntity({required this.icon, required this.text});

  final IconData icon;
  final String text;
}

/// The three daily shifts (`p_period` in the schedule). Their times come
/// from the compound's `shifts` setting on the server.
enum ShiftPeriod {
  morning('morning'),
  evening('evening'),
  night('night');

  const ShiftPeriod(this.code);

  final String code;

  static ShiftPeriod? fromCodeOrNull(String? value) {
    for (final period in ShiftPeriod.values) {
      if (period.code == value) return period;
    }
    return null;
  }
}

/// A started shift (`ops.shift_sessions`). Its id is needed for breaks and
/// for ending the shift.
class ShiftSessionEntity extends Equatable {
  const ShiftSessionEntity({
    required this.sessionId,
    this.startedAt,
    this.endedAt,
  });

  final String sessionId;
  final DateTime? startedAt;

  /// Set once the shift was handed over with `end_shift`.
  final DateTime? endedAt;

  bool get isRunning => endedAt == null;

  @override
  List<Object?> get props => [sessionId, startedAt, endedAt];
}

abstract interface class ShiftRepository {
  /// `my_current_shift` — null when nothing is scheduled today.
  ResultFuture<MyShiftEntity?> getMyCurrentShift(int compoundId);

  /// `start_shift` — calling it again returns the same session.
  ResultFuture<ShiftSessionEntity> startMyShift(String scheduleId);

  /// The break started on this phone in [sessionId] and not ended yet.
  ResultFuture<RunningBreakEntity?> getMyRunningBreak(String sessionId);

  /// `start_break` — one break at a time, inside a running shift.
  ResultFuture<RunningBreakEntity> startMyBreak({
    required String sessionId,
    required BreakKind kind,
    String? reasonCode,
  });

  /// `end_break` — back on duty.
  ResultVoid endMyBreak(String breakId);

  /// `end_shift` — closes the shift and hands over to the next person.
  /// [voiceNote] is uploaded first; [compoundId] is needed only for it.
  ResultVoid endMyShift({
    required String sessionId,
    String? note,
    int? compoundId,
    VoiceNote? voiceNote,
  });
}

/// Ends the running break so the staff member is on duty again.
class EndMyBreak extends UseCase<void, String> {
  const EndMyBreak(this._repository);

  final ShiftRepository _repository;

  @override
  ResultVoid call(String breakId) => _repository.endMyBreak(breakId);
}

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

/// Today's shift of the signed-in staff member in [int] compound, with the
/// previous person's handover note. Null when nothing is scheduled.
class GetMyCurrentShift extends UseCase<MyShiftEntity?, int> {
  const GetMyCurrentShift(this._repository);

  final ShiftRepository _repository;

  @override
  ResultFuture<MyShiftEntity?> call(int compoundId) =>
      _repository.getMyCurrentShift(compoundId);
}

/// The break this phone started in the session with the given id, if it
/// was not ended yet.
class GetMyRunningBreak extends UseCase<RunningBreakEntity?, String> {
  const GetMyRunningBreak(this._repository);

  final ShiftRepository _repository;

  @override
  ResultFuture<RunningBreakEntity?> call(String sessionId) =>
      _repository.getMyRunningBreak(sessionId);
}

class StartMyBreakParams extends Equatable {
  const StartMyBreakParams({
    required this.sessionId,
    required this.kind,
    this.reasonCode,
  });

  final String sessionId;
  final BreakKind kind;

  /// Required by the server for `tech_pause` only.
  final String? reasonCode;

  @override
  List<Object?> get props => [sessionId, kind, reasonCode];
}

/// Starts a break. Fails with `break_running` when one already runs and
/// with `shift_not_running` when the shift was not started or has ended.
class StartMyBreak extends UseCase<RunningBreakEntity, StartMyBreakParams> {
  const StartMyBreak(this._repository);

  final ShiftRepository _repository;

  @override
  ResultFuture<RunningBreakEntity> call(StartMyBreakParams params) =>
      _repository.startMyBreak(
        sessionId: params.sessionId,
        kind: params.kind,
        reasonCode: params.reasonCode,
      );
}

/// Opens the shift of one schedule row. Fails with `too_early` more than
/// 30 minutes before the start, and with `shift_over` after the end.
class StartMyShift extends UseCase<ShiftSessionEntity, String> {
  const StartMyShift(this._repository);

  final ShiftRepository _repository;

  @override
  ResultFuture<ShiftSessionEntity> call(String scheduleId) =>
      _repository.startMyShift(scheduleId);
}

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

class ShiftRepositoryImpl implements ShiftRepository {
  ShiftRepositoryImpl(this._remote, this._local);

  final ShiftRemoteDataSource _remote;
  final ShiftLocalDataSource _local;

  @override
  ResultFuture<MyShiftEntity?> getMyCurrentShift(int compoundId) =>
      runAndCatchFailure(() => _remote.fetchMyCurrentShift(compoundId));

  @override
  ResultFuture<ShiftSessionEntity> startMyShift(String scheduleId) =>
      runAndCatchFailure(() => _remote.startMyShift(scheduleId));

  @override
  ResultFuture<RunningBreakEntity?> getMyRunningBreak(String sessionId) =>
      runAndCatchFailure(() => _local.readRunningBreakOfSession(sessionId));

  @override
  ResultFuture<RunningBreakEntity> startMyBreak({
    required String sessionId,
    required BreakKind kind,
    String? reasonCode,
  }) =>
      runAndCatchFailure(() async {
        final runningBreak = await _remote.startMyBreak(
          sessionId: sessionId,
          kind: kind,
          reasonCode: reasonCode,
        );
        await _local.saveRunningBreak(
          sessionId: sessionId,
          runningBreak: runningBreak,
        );
        return runningBreak;
      });

  @override
  ResultVoid endMyBreak(String breakId) => runAndCatchFailure(() async {
        await _remote.endMyBreak(breakId);
        await _local.forgetRunningBreak();
      });

  @override
  ResultVoid endMyShift({
    required String sessionId,
    String? note,
    int? compoundId,
    VoiceNote? voiceNote,
  }) =>
      runAndCatchFailure(() async {
        await _remote.endMyShift(
          sessionId: sessionId,
          note: note,
          compoundId: compoundId,
          voiceNote: voiceNote,
        );
        await _local.forgetRunningBreak();
      });
}

/// «الصباحية» / «Morning»… for a period the server sent.
String shiftPeriodName(ShiftPeriod? period) => switch (period) {
      ShiftPeriod.morning => LocaleKeys.adminShiftsMorning.tr(),
      ShiftPeriod.evening => LocaleKeys.adminShiftsEvening.tr(),
      ShiftPeriod.night => LocaleKeys.adminShiftsNight.tr(),
      null => LocaleKeys.shiftPreviousShift.tr(),
    };

String breakKindTitle(BreakKind kind) => switch (kind) {
      BreakKind.prayer => LocaleKeys.breakTimePrayer.tr(),
      BreakKind.food => LocaleKeys.breakTimeFood.tr(),
      BreakKind.rest || BreakKind.techPause => LocaleKeys.breakTimeRest.tr(),
    };

String breakKindStartLabel(BreakKind kind) => switch (kind) {
      BreakKind.prayer => LocaleKeys.breakTimeStartPrayer.tr(),
      BreakKind.food => LocaleKeys.breakTimeStartFood.tr(),
      BreakKind.rest ||
      BreakKind.techPause =>
        LocaleKeys.breakTimeStartRest.tr(),
    };

/// «6:00 م» / «6:00 PM»: 12-hour clock in the phone's time zone.
String clockOf(DateTime moment) {
  final local = moment.toLocal();
  final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minutes = local.minute.toString().padLeft(2, '0');
  final period =
      local.hour < 12 ? LocaleKeys.commonAm.tr() : LocaleKeys.commonPm.tr();
  return '$hour12:$minutes $period';
}

/// «الخميس 29 أكتوبر» / «Thursday 29 October». The day number is always
/// written with Western digits, like every number in the design.
String dayAndDateOf(DateTime moment, String languageCode) {
  final local = moment.toLocal();
  final weekday = DateFormat('EEEE', languageCode).format(local);
  final month = DateFormat('MMMM', languageCode).format(local);
  return '$weekday ${local.day} $month';
}

/// App-wide: the staff member's shift today, whether it is running and
/// whether they are on a break. The gate home reads it to block scanning
/// during a break.
///
/// Every action returns the [Failure] to show, or null when it worked.
class MyShiftCubit extends Cubit<MyShiftState> {
  MyShiftCubit(
    this._staffSession,
    this._getMyCurrentShift,
    this._getMyRunningBreak,
    this._startMyShift,
    this._startMyBreak,
    this._endMyBreak,
    this._endMyShift,
  ) : super(const MyShiftState()) {
    _forgetOnSignOut = _staffSession.stream.listen((session) {
      if (session.status == StaffSessionStatus.signedOut) {
        emit(const MyShiftState());
      }
    });
  }

  final StaffSessionCubit _staffSession;
  final GetMyCurrentShift _getMyCurrentShift;
  final GetMyRunningBreak _getMyRunningBreak;
  final StartMyShift _startMyShift;
  final StartMyBreak _startMyBreak;
  final EndMyBreak _endMyBreak;
  final EndMyShift _endMyShift;
  late final StreamSubscription<StaffSessionState> _forgetOnSignOut;

  int? get _compoundId => _staffSession.state.access?.compoundId;

  Future<void> loadMyCurrentShift() async {
    final compoundId = _compoundId;
    if (compoundId == null) {
      emit(const MyShiftState(
        status: MyShiftStatus.failure,
        loadFailure: UnauthenticatedFailure(),
      ));
      return;
    }
    emit(MyShiftState(
      status: MyShiftStatus.loading,
      shift: state.shift,
      runningBreak: state.runningBreak,
    ));
    final result = await _getMyCurrentShift(compoundId);
    if (isClosed) return;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      // Keeps the last known shift: the gate reads its post (gate_id) from
      // it, so one failed reload must not stop the gate from working.
      emit(MyShiftState(
        status: MyShiftStatus.failure,
        shift: state.shift,
        runningBreak: state.runningBreak,
        loadFailure: failure,
      ));
      return;
    }
    final shift = result.getOrElse((_) => null);
    if (shift == null) {
      emit(const MyShiftState(status: MyShiftStatus.nothingScheduled));
      return;
    }
    final sessionId = shift.isRunning ? shift.session!.sessionId : null;
    final runningBreak = sessionId == null
        ? null
        : (await _getMyRunningBreak(sessionId)).getOrElse((_) => null);
    if (isClosed) return;
    emit(MyShiftState(
      status: MyShiftStatus.ready,
      shift: shift,
      runningBreak: runningBreak,
    ));
  }

  /// Reads the shift again when the app comes back to the foreground, so a
  /// shift that ended or was handed over meanwhile is seen. Does nothing
  /// before the first load or while an action is being sent.
  Future<void> refreshMyCurrentShift() async {
    if (state.shift == null ||
        state.isSubmitting ||
        state.status == MyShiftStatus.loading) {
      return;
    }
    await loadMyCurrentShift();
  }

  Future<Failure?> startMyShift() async {
    final shift = state.shift;
    if (shift == null || state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true));
    final result = await _startMyShift(shift.scheduleId);
    if (isClosed) return null;
    return result.match<Failure?>(
      (failure) {
        emit(state.copyWith(isSubmitting: false));
        return failure;
      },
      (session) {
        emit(state.copyWith(
          shift: shift.copyWithSession(session),
          isSubmitting: false,
        ));
        return null;
      },
    );
  }

  Future<Failure?> startMyBreak(BreakKind kind, {String? reasonCode}) async {
    final sessionId = state.runningSessionId;
    if (sessionId == null) {
      return const BusinessRuleFailure(code: 'shift_not_running');
    }
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true));
    final result = await _startMyBreak(
      StartMyBreakParams(
        sessionId: sessionId,
        kind: kind,
        reasonCode: reasonCode,
      ),
    );
    if (isClosed) return null;
    return result.match<Failure?>(
      (failure) {
        emit(state.copyWith(isSubmitting: false));
        return failure;
      },
      (runningBreak) {
        emit(state.copyWith(runningBreak: runningBreak, isSubmitting: false));
        return null;
      },
    );
  }

  Future<Failure?> endMyBreak() async {
    final runningBreak = state.runningBreak;
    if (runningBreak == null || state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true));
    final result = await _endMyBreak(runningBreak.breakId);
    if (isClosed) return null;
    return result.match<Failure?>(
      (failure) {
        emit(state.copyWith(isSubmitting: false));
        return failure;
      },
      (_) {
        emit(state.copyWith(clearRunningBreak: true, isSubmitting: false));
        return null;
      },
    );
  }

  /// Hands over with an optional [note] for the next person.
  Future<Failure?> endMyShift(String? note, {VoiceNote? voiceNote}) async {
    final sessionId = state.runningSessionId;
    if (sessionId == null) {
      return const BusinessRuleFailure(code: 'shift_not_running');
    }
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true));
    final result = await _endMyShift(
      EndMyShiftParams(
        sessionId: sessionId,
        note: note,
        compoundId: _compoundId,
        voiceNote: voiceNote,
      ),
    );
    if (isClosed) return null;
    return result.match<Failure?>(
      (failure) {
        emit(state.copyWith(isSubmitting: false));
        return failure;
      },
      (_) {
        // The next shift (if any) is read again when the start screen opens.
        emit(const MyShiftState());
        return null;
      },
    );
  }

  @override
  Future<void> close() async {
    await _forgetOnSignOut.cancel();
    return super.close();
  }
}

enum MyShiftStatus { initial, loading, ready, nothingScheduled, failure }

class MyShiftState extends Equatable {
  const MyShiftState({
    this.status = MyShiftStatus.initial,
    this.shift,
    this.runningBreak,
    this.isSubmitting = false,
    this.loadFailure,
  });

  final MyShiftStatus status;

  /// Today's shift; set when [status] is ready.
  final MyShiftEntity? shift;

  /// Set while the staff member is on a break (off duty).
  final RunningBreakEntity? runningBreak;

  /// True while start / break / end is being sent.
  final bool isSubmitting;

  /// Why loading the shift failed; set when [status] is failure.
  final Failure? loadFailure;

  bool get isLoading =>
      status == MyShiftStatus.initial || status == MyShiftStatus.loading;
  bool get isOnBreak => runningBreak != null;
  String? get runningSessionId =>
      (shift?.isRunning ?? false) ? shift!.session!.sessionId : null;

  MyShiftState copyWith({
    MyShiftStatus? status,
    MyShiftEntity? shift,
    RunningBreakEntity? runningBreak,
    bool clearRunningBreak = false,
    bool? isSubmitting,
  }) =>
      MyShiftState(
        status: status ?? this.status,
        shift: shift ?? this.shift,
        runningBreak:
            clearRunningBreak ? null : runningBreak ?? this.runningBreak,
        isSubmitting: isSubmitting ?? this.isSubmitting,
        loadFailure: loadFailure,
      );

  @override
  List<Object?> get props =>
      [status, shift, runningBreak, isSubmitting, loadFailure];
}

class BreakScreen extends StatelessWidget {
  const BreakScreen({super.key, required this.role});

  final StaffRole role;

  List<BreakTypeEntity> get _types => [
        BreakTypeEntity(
          icon: AppIcons.moonStar,
          title: LocaleKeys.breakTimePrayer.tr(),
          length: LocaleKeys.breakTimePrayerLength.tr(),
          startLabel: LocaleKeys.breakTimeStartPrayer.tr(),
          endsAt: '12:15',
        ),
        BreakTypeEntity(
          icon: AppIcons.utensils,
          title: LocaleKeys.breakTimeFood.tr(),
          length: LocaleKeys.breakTimeFoodLength.tr(),
          startLabel: LocaleKeys.breakTimeStartFood.tr(),
          endsAt: '12:30',
        ),
        BreakTypeEntity(
          icon: AppIcons.coffee,
          title: LocaleKeys.breakTimeRest.tr(),
          length: LocaleKeys.breakTimeRestLength.tr(),
          startLabel: LocaleKeys.breakTimeStartRest.tr(),
          endsAt: '12:15',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final types = _types;
    return BreakTimeSelectionScopeWidget(
      initialIndex: 1,
      builder: (context, selectedIndex, onSelected) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.breakTimeTitle.tr()),
        body: BreakTimeBody(
          types: types,
          selectedIndex: selectedIndex,
          onSelected: onSelected,
          coverLetter: LocaleKeys.breakTimeSampleCoverLetter.tr(),
          coverName: LocaleKeys.breakTimeSampleCoverName.tr(),
        ),
        pinned: BreakTimeActionsWidget(
          type: types[selectedIndex],
          onStartPressed: () => context.go(role.breakHomeLocation),
        ),
      ),
    );
  }
}

class ShiftEndScreen extends StatelessWidget {
  const ShiftEndScreen({super.key, required this.role});

  final StaffRole role;

  List<ShiftFactEntity> get _facts => [
        ShiftFactEntity(number: '128', words: LocaleKeys.shiftFactEntries.tr()),
        ShiftFactEntity(number: '2', words: LocaleKeys.shiftFactRefusals.tr()),
        ShiftFactEntity(number: '42', words: LocaleKeys.shiftFactInside.tr()),
        ShiftFactEntity(number: '1', words: LocaleKeys.shiftFactReports.tr()),
      ];

  List<ShiftHandoverItemEntity> get _items => [
        ShiftHandoverItemEntity(
            icon: AppIcons.car, text: LocaleKeys.shiftSampleTucsonItem.tr()),
        ShiftHandoverItemEntity(
          icon: AppIcons.users,
          text: LocaleKeys.shiftOverstayItem
              .tr(namedArgs: {'count': ltrIsolate('3')}),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.shiftEndTitle.tr()),
      body: ShiftEndBody(
          startTime: '06:00', endTime: '14:00', facts: _facts, items: _items),
      pinned: ShiftEndActionsWidget(
        nextShiftName: LocaleKeys.shiftSampleNextShiftName.tr(),
        onHandOverPressed: () => context.go(AppRoutes.rolePicker),
      ),
    );
  }
}

class ShiftStartScreen extends StatelessWidget {
  const ShiftStartScreen({super.key, required this.role});

  final StaffRole role;

  ShiftHandoverEntity get _handover => ShiftHandoverEntity(
        fromLetter: LocaleKeys.shiftSampleFromLetter.tr(),
        fromName: LocaleKeys.shiftSampleFromName.tr(),
        shiftName: LocaleKeys.shiftSampleNightShift.tr(),
        handedOverAt: '05:52',
        note: LocaleKeys.shiftSampleNote.tr(),
      );

  @override
  Widget build(BuildContext context) {
    final handover = _handover;
    return AppScaffold(
      body: ShiftStartBody(
        greeting: LocaleKeys.commonGoodMorning
            .tr(namedArgs: {'name': role.staffNameKey.tr().split(' ').first}),
        date: LocaleKeys.shiftSampleDate.tr(),
        startTime: '06:00',
        endTime: '14:00',
        postName: role.postKey.tr(),
        roleName: role.titleKey.tr(),
        handover: handover,
      ),
      pinned: ShiftStartActionsWidget(
        fromName: handover.fromName,
        onStartPressed: () => context.go(role.homeLocation),
      ),
    );
  }
}

/// `/break/:role` with a backend: pick prayer, food or rest and call
/// `start_break`; while a break runs the same screen ends it (`end_break`),
/// so every shift role can come back on duty from «المزيد».
class StaffBreakScreen extends StatelessWidget {
  const StaffBreakScreen({super.key, required this.role});

  final StaffRole role;

  static const List<BreakKind> _kinds = BreakKind.selectableOnBreakScreen;

  static IconData _iconOf(BreakKind kind) => switch (kind) {
        BreakKind.prayer => AppIcons.moonStar,
        BreakKind.food => AppIcons.utensils,
        BreakKind.rest || BreakKind.techPause => AppIcons.coffee,
      };

  /// [endsAt] is the server's end when the break runs, else now + length.
  static BreakTypeEntity _typeOf(BreakKind kind, {DateTime? endsAt}) =>
      BreakTypeEntity(
        icon: _iconOf(kind),
        title: breakKindTitle(kind),
        length: LocaleKeys.breakTimeMinutes
            .tr(namedArgs: {'count': '${kind.defaultMinutes}'}),
        startLabel: breakKindStartLabel(kind),
        endsAt: clockOf(
          endsAt ?? DateTime.now().add(Duration(minutes: kind.defaultMinutes)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final myShift = serviceLocator<MyShiftCubit>();
    return BlocBuilder<MyShiftCubit, MyShiftState>(
      bloc: myShift,
      builder: (context, state) {
        final runningBreak = state.runningBreak;
        if (runningBreak != null) {
          return _buildRunningBreak(context, myShift, state, runningBreak);
        }
        return _buildBreakChoice(context, myShift, state);
      },
    );
  }

  Widget _buildBreakChoice(
    BuildContext context,
    MyShiftCubit myShift,
    MyShiftState state,
  ) {
    final types = [for (final kind in _kinds) _typeOf(kind)];
    return BreakTimeSelectionScopeWidget(
      initialIndex: _kinds.indexOf(BreakKind.food),
      builder: (context, selectedIndex, onSelected) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.breakTimeTitle.tr()),
        body: BreakTimeBody(
          types: types,
          selectedIndex: selectedIndex,
          onSelected: state.isSubmitting ? null : onSelected,
        ),
        pinned: BreakTimeActionsWidget(
          type: types[selectedIndex],
          isLoading: state.isSubmitting,
          onStartPressed: () =>
              _startBreak(context, myShift, _kinds[selectedIndex]),
        ),
      ),
    );
  }

  Widget _buildRunningBreak(
    BuildContext context,
    MyShiftCubit myShift,
    MyShiftState state,
    RunningBreakEntity runningBreak,
  ) {
    final kind =
        _kinds.contains(runningBreak.kind) ? runningBreak.kind : BreakKind.rest;
    final type = _typeOf(kind, endsAt: runningBreak.endsAt);
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.breakTimeTitle.tr()),
      body: BreakTimeBody(
        types: [type],
        selectedIndex: 0,
        heading: LocaleKeys.breakTimeRunningHeading.tr(),
        line: LocaleKeys.breakTimeEndsHint
            .tr(namedArgs: {'time': formatClock(type.endsAt)}),
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
          label: LocaleKeys.breakTimeEnd.tr(),
          icon: AppIcons.play,
          isLoading: state.isSubmitting,
          onPressed: () => _endBreak(context, myShift),
        ),
      ),
    );
  }

  Future<void> _startBreak(
    BuildContext context,
    MyShiftCubit myShift,
    BreakKind kind,
  ) async {
    final failure = await myShift.startMyBreak(kind);
    if (!context.mounted) return;
    if (failure != null) {
      context.showFailureMessage(failure);
      return;
    }
    context.go(role.breakHomeLocation);
  }

  Future<void> _endBreak(BuildContext context, MyShiftCubit myShift) async {
    final failure = await myShift.endMyBreak();
    if (!context.mounted) return;
    if (failure != null) {
      context.showFailureMessage(failure);
      return;
    }
    context.go(role.homeLocation);
  }
}

/// `/shift-end/:role` with a backend: the shift's times, an optional note
/// and voice note for the next person, and «سلّم الوردية» which uploads the
/// voice note and calls `end_shift`. The shift is handed over only after
/// its scheduled end time; until then the button is off.
///
/// The counts of the summary (entries, refusals…) are stored by the server
/// when the shift ends and are not readable before, so they are not shown.
class StaffShiftEndScreen extends StatefulWidget {
  const StaffShiftEndScreen({super.key, required this.role});

  final StaffRole role;

  @override
  State<StaffShiftEndScreen> createState() => _StaffShiftEndScreenState();
}

class _StaffShiftEndScreenState extends State<StaffShiftEndScreen> {
  final MyShiftCubit _myShift = serviceLocator<MyShiftCubit>();
  final TextEditingController _noteController = TextEditingController();
  VoiceNote? _voiceNote;

  /// Rebuilds now and then so the button turns on when the shift ends.
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    if (_myShift.state.shift == null) _myShift.loadMyCurrentShift();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyShiftCubit, MyShiftState>(
      bloc: _myShift,
      builder: (context, state) {
        final shift = state.shift;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.shiftEndTitle.tr()),
          body: shift == null
              ? const ShiftStatusBody.loading()
              : ShiftEndBody(
                  startTime: clockOf(shift.startsAt),
                  endTime: clockOf(shift.endsAt),
                  facts: const [],
                  items: const [],
                  noteController: _noteController,
                  voiceNote: AppVoiceNoteRecorder(
                    isEnabled: !state.isSubmitting,
                    onChanged: (note) => _voiceNote = note,
                  ),
                ),
          pinned: shift == null
              ? null
              : ShiftEndActionsWidget(
                  isLoading: state.isSubmitting,
                  explanation: _isOver(shift.endsAt)
                      ? null
                      : LocaleKeys.shiftEndNotYet.tr(
                          namedArgs: {'time': clockOf(shift.endsAt)}),
                  onHandOverPressed: _isOver(shift.endsAt)
                      ? () => _handOver(context)
                      : null,
                ),
        );
      },
    );
  }

  static bool _isOver(DateTime endsAt) => !DateTime.now().isBefore(endsAt);

  Future<void> _handOver(BuildContext context) async {
    final failure = await _myShift.endMyShift(
      _noteController.text,
      voiceNote: _voiceNote,
    );
    if (!context.mounted) return;
    if (failure != null) {
      final shift = _myShift.state.shift;
      if (failure.code == 'shift_not_over' && shift != null) {
        context.showAppMessage(LocaleKeys.shiftEndNotYet
            .tr(namedArgs: {'time': clockOf(shift.endsAt)}));
        return;
      }
      context.showFailureMessage(failure);
      return;
    }
    context.showAppMessage(LocaleKeys.shiftHandedOverMessage.tr());
    // With several roles the next one is picked; with one, the start
    // screen shows the next shift when it is due.
    final roles = serviceLocator<StaffSessionCubit>().state.roles;
    context.go(
      roles.length > 1
          ? AppRoutes.rolePicker
          : AppRoutes.shiftStartFor(widget.role),
    );
  }
}

/// `/shift-start/:role` with a backend: today's shift from the schedule
/// (`my_current_shift`), the previous person's note, one button that calls
/// `start_shift`. A shift that is already running opens the role's home.
class StaffShiftStartScreen extends StatefulWidget {
  const StaffShiftStartScreen({super.key, required this.role});

  final StaffRole role;

  @override
  State<StaffShiftStartScreen> createState() => _StaffShiftStartScreenState();
}

class _StaffShiftStartScreenState extends State<StaffShiftStartScreen> {
  final MyShiftCubit _myShift = serviceLocator<MyShiftCubit>();

  @override
  void initState() {
    super.initState();
    _myShift.loadMyCurrentShift();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MyShiftCubit, MyShiftState>(
      bloc: _myShift,
      // Opens the home once the shift is known to run: right after
      // starting it, or when it was started earlier.
      listenWhen: (previous, current) =>
          _isRunningAndLoaded(current) && !_isRunningAndLoaded(previous),
      listener: (context, state) => context.go(widget.role.homeLocation),
      builder: (context, state) {
        final shift = state.shift;
        if (state.status == MyShiftStatus.ready &&
            shift != null &&
            !shift.isStarted) {
          return _buildShiftToStart(context, shift, state.isSubmitting);
        }
        return AppScaffold(
          body: _buildStatus(state),
          pinned: state.isLoading || _isRunningAndLoaded(state)
              ? null
              : AppPinnedActions(
                  // Without a shift there is nothing to do here, so the
                  // staff member can leave (or try again later).
                  secondary: AppSecondaryButton(
                    label: LocaleKeys.commonSignOut.tr(),
                    icon: AppIcons.logOut,
                    onPressed: () =>
                        StaffEntryNavigation.signOutAndLeave(context),
                  ),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.shiftReload.tr(),
                    icon: AppIcons.rotateCw,
                    onPressed: _myShift.loadMyCurrentShift,
                  ),
                ),
        );
      },
    );
  }

  static bool _isRunningAndLoaded(MyShiftState state) =>
      state.status == MyShiftStatus.ready && (state.shift?.isRunning ?? false);

  Widget _buildStatus(MyShiftState state) {
    // A running shift opens the home (see the listener). If reading it
    // failed, the failure is shown below with «إعادة المحاولة».
    if (state.isLoading || _isRunningAndLoaded(state)) {
      return const ShiftStatusBody.loading();
    }
    return switch (state.status) {
      MyShiftStatus.nothingScheduled => ShiftStatusBody.message(
          icon: AppIcons.calendarX,
          title: LocaleKeys.shiftNoShiftTitle.tr(),
          line: LocaleKeys.shiftNoShiftLine.tr(),
        ),
      MyShiftStatus.failure => ShiftStatusBody.message(
          icon: AppIcons.wifiOff,
          title: LocaleKeys.shiftLoadFailedTitle.tr(),
          line: (state.loadFailure ?? const UnknownFailure())
              .toLocalizedMessage(),
        ),
      // Ready but already handed over.
      _ => ShiftStatusBody.message(
          icon: AppIcons.circleCheck,
          title: LocaleKeys.shiftHandedOverTitle.tr(),
          line: LocaleKeys.shiftHandedOverLine.tr(),
        ),
    };
  }

  Widget _buildShiftToStart(
    BuildContext context,
    MyShiftEntity shift,
    bool isStarting,
  ) {
    final handover = _handoverToShow(shift);
    return AppScaffold(
      body: ShiftStartBody(
        greeting: _greeting(context.locale.languageCode),
        date: dayAndDateOf(shift.startsAt, context.locale.languageCode),
        startTime: clockOf(shift.startsAt),
        endTime: clockOf(shift.endsAt),
        postName: shift.postName ?? widget.role.postKey.tr(),
        roleName: widget.role.titleKey.tr(),
        handover: handover,
      ),
      pinned: ShiftStartActionsWidget(
        fromName: shift.previousHandover?.fromName,
        isLoading: isStarting,
        onStartPressed: () => _startShift(context, shift),
      ),
    );
  }

  /// «صباح الخير، محمود» when the name is known, else «صباح الخير».
  String _greeting(String languageCode) {
    final name = StaffCompound.nameOr('', languageCode: languageCode).trim();
    if (name.isEmpty) return LocaleKeys.shiftGreeting.tr();
    return LocaleKeys.commonGoodMorning
        .tr(namedArgs: {'name': name.split(' ').first});
  }

  ShiftHandoverEntity? _handoverToShow(MyShiftEntity shift) {
    final previous = shift.previousHandover;
    if (previous == null) return null;
    final fromName = previous.fromName ?? LocaleKeys.shiftPreviousShift.tr();
    final handedOverAt = previous.handedOverAt;
    return ShiftHandoverEntity(
      fromLetter: firstLetter(fromName),
      fromName: fromName,
      shiftName: shiftPeriodName(previous.period),
      handedOverAt: handedOverAt == null ? '--:--' : clockOf(handedOverAt),
      note: previous.hasNote
          ? previous.note!
          : previous.hasVoiceNote
              ? ''
              : LocaleKeys.shiftNoNote.tr(),
      audioPath: previous.hasVoiceNote ? previous.audioPath : null,
      audioSeconds: previous.audioSeconds,
    );
  }

  Future<void> _startShift(BuildContext context, MyShiftEntity shift) async {
    final failure = await _myShift.startMyShift();
    if (failure == null || !context.mounted) return;
    if (failure.code == 'too_early') {
      context.showAppMessage(LocaleKeys.shiftTooEarly.tr(
          namedArgs: {'time': formatClock(clockOf(shift.earliestStartAt))}));
      return;
    }
    context.showFailureMessage(failure);
  }
}

class BreakTimeActionsWidget extends StatelessWidget {
  const BreakTimeActionsWidget(
      {super.key,
      required this.type,
      this.onStartPressed,
      this.isLoading = false});

  final BreakTypeEntity type;
  final VoidCallback? onStartPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: LocaleKeys.breakTimeEndsHint
          .tr(namedArgs: {'time': formatClock(type.endsAt)}),
      primary: AppPrimaryButton(
          label: type.startLabel,
          icon: type.icon,
          onPressed: onStartPressed,
          isLoading: isLoading),
    );
  }
}

class BreakTimeBody extends StatelessWidget {
  const BreakTimeBody({
    super.key,
    required this.types,
    required this.selectedIndex,
    this.coverLetter,
    this.coverName,
    this.onSelected,
    this.heading,
    this.line,
  });

  final List<BreakTypeEntity> types;
  final int selectedIndex;

  /// The cover card is hidden when the cover is not known.
  final String? coverLetter;
  final String? coverName;
  final ValueChanged<int>? onSelected;

  /// Defaults to «اختر نوع الاستراحة» and its line.
  final String? heading;
  final String? line;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(heading ?? LocaleKeys.breakTimeHeading.tr(),
              style: AppTextStyles.title.tint(palette.text)),
          Gap.h4,
          Text(line ?? LocaleKeys.breakTimeLine.tr(),
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
          Gap.h16,
          BreakTimeTypesListWidget(
              types: types,
              selectedIndex: selectedIndex,
              onSelected: onSelected),
          if (coverLetter != null && coverName != null) ...[
            Gap.h12,
            BreakTimeCoverCardWidget(
                coverLetter: coverLetter!, coverName: coverName!),
          ],
        ],
      ),
    );
  }
}

class BreakTimeCoverCardWidget extends StatelessWidget {
  const BreakTimeCoverCardWidget(
      {super.key, required this.coverLetter, required this.coverName});

  final String coverLetter;
  final String coverName;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Row(
        children: [
          AppLetterAvatar(letter: coverLetter),
          Gap.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.breakTimeCoverTitle
                      .tr(namedArgs: {'name': coverName}),
                  style: AppTextStyles.rowTitle.tint(palette.text),
                ),
                Text(LocaleKeys.breakTimeCoverLine.tr(),
                    style: AppTextStyles.secondary.tint(palette.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BreakTimeSelectionScopeWidget extends StatefulWidget {
  const BreakTimeSelectionScopeWidget(
      {super.key, required this.builder, this.initialIndex = 0});

  final Widget Function(
          BuildContext context, int selectedIndex, ValueChanged<int> onSelected)
      builder;
  final int initialIndex;

  @override
  State<BreakTimeSelectionScopeWidget> createState() =>
      _BreakTimeSelectionScopeWidgetState();
}

class _BreakTimeSelectionScopeWidgetState
    extends State<BreakTimeSelectionScopeWidget> {
  late int _selectedIndex = widget.initialIndex;

  void _select(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _selectedIndex, _select);
}

class BreakTimeTypesListWidget extends StatelessWidget {
  const BreakTimeTypesListWidget(
      {super.key,
      required this.types,
      required this.selectedIndex,
      this.onSelected});

  final List<BreakTypeEntity> types;
  final int selectedIndex;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < types.length; i++) ...[
          if (i > 0) Gap.h8,
          AppSelectionCard(
            icon: types[i].icon,
            title: types[i].title,
            subtitle: types[i].length,
            isSelected: i == selectedIndex,
            onTap: onSelected == null ? null : () => onSelected!(i),
          ),
        ],
      ],
    );
  }
}

class ShiftEndActionsWidget extends StatelessWidget {
  const ShiftEndActionsWidget(
      {super.key,
      this.nextShiftName,
      this.onHandOverPressed,
      this.isLoading = false,
      this.explanation});

  /// Who takes over; the hint leaves the name out when it is unknown.
  final String? nextShiftName;
  final VoidCallback? onHandOverPressed;
  final bool isLoading;

  /// Replaces the hint, e.g. while the shift time is not over yet.
  final String? explanation;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: explanation ??
          (nextShiftName == null
          ? LocaleKeys.shiftEndHintNoName.tr()
              : LocaleKeys.shiftEndHint
                  .tr(namedArgs: {'name': nextShiftName!})),
      primary: AppPrimaryButton(
          label: LocaleKeys.shiftHandOver.tr(),
          icon: AppIcons.send,
          onPressed: onHandOverPressed,
          isLoading: isLoading),
    );
  }
}

class ShiftEndBody extends StatelessWidget {
  const ShiftEndBody({
    super.key,
    required this.startTime,
    required this.endTime,
    required this.facts,
    required this.items,
    this.noteController,
    this.voiceNote,
  });

  final String startTime;
  final String endTime;
  final List<ShiftFactEntity> facts;
  final List<ShiftHandoverItemEntity> items;
  final TextEditingController? noteController;

  /// The voice note recorder, shown under the note when given.
  final Widget? voiceNote;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShiftEndSummaryCardWidget(
              startTime: startTime, endTime: endTime, facts: facts),
          if (items.isNotEmpty) ...[
            AppSectionHeader(title: LocaleKeys.shiftHandingOverSection.tr()),
            ShiftEndItemsCardWidget(items: items),
          ],
          Gap.h12,
          ShiftEndNoteCardWidget(controller: noteController),
          if (voiceNote case final voiceNote?) ...[
            Gap.h12,
            AppCard(child: voiceNote),
          ],
        ],
      ),
    );
  }
}

class ShiftEndItemsCardWidget extends StatelessWidget {
  const ShiftEndItemsCardWidget({super.key, required this.items});

  final List<ShiftHandoverItemEntity> items;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Gap.h12,
            Row(
              children: [
                AppIconCircle(icon: items[i].icon),
                Gap.w12,
                Expanded(
                    child: Text(items[i].text,
                        style: AppTextStyles.body.tint(palette.text))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class ShiftEndNoteCardWidget extends StatelessWidget {
  const ShiftEndNoteCardWidget({super.key, this.controller});

  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AppNoteField(
        label: LocaleKeys.shiftNoteLabel.tr(),
        hint: LocaleKeys.shiftNoteHint.tr(),
        controller: controller,
        isOnCard: true,
      ),
    );
  }
}

class ShiftEndSummaryCardWidget extends StatelessWidget {
  const ShiftEndSummaryCardWidget(
      {super.key,
      required this.startTime,
      required this.endTime,
      required this.facts});

  final String startTime;
  final String endTime;
  final List<ShiftFactEntity> facts;

  @override
  Widget build(BuildContext context) {
    return AppDarkCard(
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStatusChip(
                icon: AppIcons.clock,
                label: formatTimeRange(startTime, endTime)),
            Gap.h12,
            Text(LocaleKeys.shiftSummaryTitle.tr(),
                style: AppTextStyles.rowTitle.tint(context.palette.text)),
            Gap.h12,
            AppFactList(facts: [
              for (final fact in facts)
                AppFactData(number: fact.number, words: fact.words)
            ]),
          ],
        ),
      ),
    );
  }
}

class ShiftStartActionsWidget extends StatelessWidget {
  const ShiftStartActionsWidget(
      {super.key, this.fromName, this.onStartPressed, this.isLoading = false});

  /// Who hands over; the hint leaves the name out when it is unknown.
  final String? fromName;
  final VoidCallback? onStartPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: fromName == null
          ? LocaleKeys.shiftStartHintNoName.tr()
          : LocaleKeys.shiftStartHint.tr(namedArgs: {'name': fromName!}),
      primary: AppPrimaryButton(
          label: LocaleKeys.shiftStart.tr(),
          icon: AppIcons.play,
          onPressed: onStartPressed,
          isLoading: isLoading),
    );
  }
}

class ShiftStartBody extends StatelessWidget {
  const ShiftStartBody({
    super.key,
    required this.greeting,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.postName,
    required this.roleName,
    this.handover,
  });

  /// For example «صباح الخير، محمود».
  final String greeting;
  final String date;
  final String startTime;
  final String endTime;
  final String postName;
  final String roleName;

  /// Hidden when the previous shift left nothing.
  final ShiftHandoverEntity? handover;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: greeting,
          subtitle: LocaleKeys.shiftReadyLine.tr(),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ShiftStartSummaryCardWidget(
                date: date,
                startTime: startTime,
                endTime: endTime,
                postName: postName,
                roleName: roleName,
              ),
              if (handover case final handover?) ...[
                AppSectionHeader(title: LocaleKeys.shiftHandoverSection.tr()),
                ShiftStartHandoverCardWidget(handover: handover),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class ShiftStartHandoverCardWidget extends StatelessWidget {
  const ShiftStartHandoverCardWidget({super.key, required this.handover});

  final ShiftHandoverEntity handover;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppLetterAvatar(letter: handover.fromLetter),
              Gap.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(handover.fromName,
                        style: AppTextStyles.rowTitle.tint(palette.text)),
                    Text(
                      LocaleKeys.shiftHandoverLine.tr(
                        namedArgs: {
                          'shift': handover.shiftName,
                          'time': formatClock(handover.handedOverAt)
                        },
                      ),
                      style:
                          AppTextStyles.secondary.tint(palette.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (handover.note.isNotEmpty) ...[
            Gap.h12,
            Text(handover.note, style: AppTextStyles.body.tint(palette.text)),
          ],
          if (handover.audioPath case final audioPath?) ...[
            Gap.h12,
            AppVoiceNotePlayer(
              seconds: handover.audioSeconds,
              loadUrl: () => serviceLocator<StorageFiles>().signedUrl(
                bucket: StorageFiles.handoverAudio,
                path: audioPath,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ShiftStartSummaryCardWidget extends StatelessWidget {
  const ShiftStartSummaryCardWidget({
    super.key,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.postName,
    required this.roleName,
  });

  final String date;
  final String startTime;
  final String endTime;
  final String postName;
  final String roleName;

  @override
  Widget build(BuildContext context) {
    return AppDarkCard(
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStatusChip(icon: AppIcons.calendar, label: date),
            Gap.h16,
            Text(formatTimeRange(startTime, endTime),
                style: AppTextStyles.bigNumber.tint(context.palette.text)),
            Gap.h4,
            Text(
              LocaleKeys.shiftPostLine
                  .tr(namedArgs: {'post': postName, 'role': roleName}),
              style: AppTextStyles.body.tint(context.palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the shift screens show while the shift loads, or when there is no
/// shift to work on (nothing scheduled, already handed over, failed).
class ShiftStatusBody extends StatelessWidget {
  const ShiftStatusBody.loading({super.key})
      : icon = null,
        title = null,
        line = null;

  const ShiftStatusBody.message({
    super.key,
    required IconData this.icon,
    required String this.title,
    required String this.line,
  });

  final IconData? icon;
  final String? title;
  final String? line;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return Padding(
      padding: EdgeInsets.only(top: AppSpace.s64 * 2),
      child: Center(
        child: icon == null
            ? const AppLoadingSpinner()
            : AppEmptyState(icon: icon, title: title!, line: line!),
      ),
    );
  }
}
