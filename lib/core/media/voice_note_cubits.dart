import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:record/record.dart';

import '../localization/locale_keys.dart';
import 'voice_note.dart';

enum VoiceNoteStage { idle, recording, recorded }

class VoiceNoteRecorderState extends Equatable {
  const VoiceNoteRecorderState({
    this.stage = VoiceNoteStage.idle,
    this.seconds = 0,
    this.note,
    this.isPlaying = false,
    this.messageKey,
  });

  final VoiceNoteStage stage;

  /// Seconds recorded so far (while recording) or in total (recorded).
  final int seconds;

  /// The finished recording; null until one is recorded or after delete.
  final VoiceNote? note;

  final bool isPlaying;

  /// A text to show once (a LocaleKeys key), e.g. when the microphone is
  /// not allowed.
  final String? messageKey;

  VoiceNoteRecorderState copyWith({
    VoiceNoteStage? stage,
    int? seconds,
    VoiceNote? Function()? note,
    bool? isPlaying,
    String? messageKey,
  }) =>
      VoiceNoteRecorderState(
        stage: stage ?? this.stage,
        seconds: seconds ?? this.seconds,
        note: note == null ? this.note : note(),
        isPlaying: isPlaying ?? this.isPlaying,
        messageKey: messageKey,
      );

  @override
  List<Object?> get props => [stage, seconds, note, isPlaying, messageKey];
}

/// Records, plays, stops and deletes one voice note on this phone.
class VoiceNoteRecorderCubit extends Cubit<VoiceNoteRecorderState> {
  VoiceNoteRecorderCubit({this.maxSeconds = 120})
      : super(const VoiceNoteRecorderState()) {
    _playerDone = _player.onPlayerComplete.listen((_) {
      if (!isClosed) emit(state.copyWith(isPlaying: false));
    });
  }

  /// Recording stops by itself at this length.
  final int maxSeconds;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  late final StreamSubscription<void> _playerDone;
  Timer? _ticker;
  String? _path;

  Future<void> start() async {
    try {
      if (!await _recorder.hasPermission()) {
        emit(state.copyWith(messageKey: LocaleKeys.commonVoiceMicDenied));
        return;
      }
      final path = '${Directory.systemTemp.path}/voice_note_'
          '${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 64000,
          sampleRate: 22050,
          numChannels: 1,
        ),
        path: path,
      );
      if (isClosed) return;
      _path = path;
      emit(const VoiceNoteRecorderState(stage: VoiceNoteStage.recording));
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (isClosed) return;
        emit(state.copyWith(seconds: state.seconds + 1));
        if (state.seconds >= maxSeconds) stop();
      });
    } catch (_) {
      emit(state.copyWith(messageKey: LocaleKeys.commonVoiceRecordFailed));
    }
  }

  Future<void> stop() async {
    _ticker?.cancel();
    _ticker = null;
    try {
      final path = await _recorder.stop() ?? _path;
      if (isClosed) return;
      // Less than a second is treated as nothing recorded.
      if (path == null || state.seconds < 1) {
        emit(const VoiceNoteRecorderState());
        return;
      }
      _path = path;
      emit(state.copyWith(
        stage: VoiceNoteStage.recorded,
        note: () => VoiceNote(filePath: path, seconds: state.seconds),
      ));
    } catch (_) {
      if (isClosed) return;
      emit(const VoiceNoteRecorderState(
          messageKey: LocaleKeys.commonVoiceRecordFailed));
    }
  }

  Future<void> togglePlay() async {
    final path = _path;
    if (path == null) return;
    try {
      if (state.isPlaying) {
        await _player.stop();
        if (!isClosed) emit(state.copyWith(isPlaying: false));
        return;
      }
      await _player.play(DeviceFileSource(path));
      if (!isClosed) emit(state.copyWith(isPlaying: true));
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(
            isPlaying: false, messageKey: LocaleKeys.commonVoicePlayFailed));
      }
    }
  }

  Future<void> delete() async {
    final path = _path;
    _path = null;
    try {
      await _player.stop();
    } catch (_) {}
    if (!isClosed) emit(const VoiceNoteRecorderState());
    if (path != null) {
      try {
        await File(path).delete();
      } catch (_) {}
    }
  }

  @override
  Future<void> close() async {
    _ticker?.cancel();
    await _playerDone.cancel();
    await _recorder.dispose();
    await _player.dispose();
    return super.close();
  }
}

class VoiceNotePlayerState extends Equatable {
  const VoiceNotePlayerState({
    this.isPlaying = false,
    this.isLoading = false,
    this.messageKey,
  });

  final bool isPlaying;
  final bool isLoading;
  final String? messageKey;

  @override
  List<Object?> get props => [isPlaying, isLoading, messageKey];
}

/// Plays a voice note kept on the server. [loadUrl] gives a link to the
/// file; it is asked for when the note is first played.
class VoiceNotePlayerCubit extends Cubit<VoiceNotePlayerState> {
  VoiceNotePlayerCubit(this.loadUrl) : super(const VoiceNotePlayerState()) {
    _playerDone = _player.onPlayerComplete.listen((_) {
      if (!isClosed) emit(const VoiceNotePlayerState());
    });
  }

  final Future<String> Function() loadUrl;
  final AudioPlayer _player = AudioPlayer();
  late final StreamSubscription<void> _playerDone;
  String? _url;

  Future<void> togglePlay() async {
    if (state.isLoading) return;
    try {
      if (state.isPlaying) {
        await _player.stop();
        if (!isClosed) emit(const VoiceNotePlayerState());
        return;
      }
      emit(const VoiceNotePlayerState(isLoading: true));
      final url = _url ??= await loadUrl();
      await _player.play(UrlSource(url));
      if (!isClosed) emit(const VoiceNotePlayerState(isPlaying: true));
    } catch (_) {
      _url = null;
      if (!isClosed) {
        emit(const VoiceNotePlayerState(
            messageKey: LocaleKeys.commonVoicePlayFailed));
      }
    }
  }

  @override
  Future<void> close() async {
    await _playerDone.cancel();
    await _player.dispose();
    return super.close();
  }
}
