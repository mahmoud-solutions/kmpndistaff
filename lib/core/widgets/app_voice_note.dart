import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../extensions/context_extensions.dart';
import '../localization/locale_keys.dart';
import '../media/voice_note.dart';
import '../media/voice_note_cubits.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';
import 'app_messages.dart';
import 'app_round_icon_button.dart';
import 'app_secondary_button.dart';

/// «1:05» for 65 seconds.
String formatVoiceSeconds(int seconds) {
  final minutes = seconds ~/ 60;
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return '$minutes:$rest';
}

/// Record, listen, stop and delete a voice note, on a card. Reports the
/// recorded note (or null after delete) through [onChanged]. The recording
/// itself is kept in a [VoiceNoteRecorderCubit].
class AppVoiceNoteRecorder extends StatelessWidget {
  const AppVoiceNoteRecorder({
    super.key,
    required this.onChanged,
    this.maxSeconds = 120,
    this.isEnabled = true,
  });

  final ValueChanged<VoiceNote?> onChanged;
  final int maxSeconds;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VoiceNoteRecorderCubit(maxSeconds: maxSeconds),
      child: BlocConsumer<VoiceNoteRecorderCubit, VoiceNoteRecorderState>(
        listenWhen: (before, now) =>
            before.note != now.note || now.messageKey != null,
        listener: (context, state) {
          if (state.messageKey case final key?) {
            context.showAppMessage(key.tr());
          }
          onChanged(state.note);
        },
        builder: (context, state) {
          final recorder = context.read<VoiceNoteRecorderCubit>();
          final palette = context.palette;
          return switch (state.stage) {
            VoiceNoteStage.idle => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSecondaryButton(
                    label: LocaleKeys.commonVoiceRecord.tr(),
                    icon: AppIcons.mic,
                    isOnCard: true,
                    height: AppSizes.cardButton,
                    onPressed: isEnabled ? recorder.start : null,
                  ),
                  Gap.h8,
                  Text(
                    LocaleKeys.commonVoiceMaxLength.tr(),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.secondary.tint(palette.textSecondary),
                  ),
                ],
              ),
            VoiceNoteStage.recording => Row(
                children: [
                  AppRoundIconButton(
                    icon: AppIcons.squareStop,
                    semanticLabel: LocaleKeys.commonVoiceStop.tr(),
                    isOnCard: true,
                    isFilled: true,
                    onPressed: recorder.stop,
                  ),
                  Gap.w12,
                  Expanded(
                    child: Text(
                      LocaleKeys.commonVoiceRecording.tr(
                        namedArgs: {'time': formatVoiceSeconds(state.seconds)},
                      ),
                      style: AppTextStyles.rowTitle.tint(palette.text),
                    ),
                  ),
                  Icon(AppIcons.mic, size: AppSizes.icon, color: palette.icon),
                ],
              ),
            VoiceNoteStage.recorded => _VoiceNoteRow(
                isPlaying: state.isPlaying,
                seconds: state.seconds,
                onPlayPressed: recorder.togglePlay,
                onDeletePressed: isEnabled ? recorder.delete : null,
              ),
          };
        },
      ),
    );
  }
}

/// Plays a voice note kept on the server. [loadUrl] gives a link to the
/// file; it is asked for when the note is first played.
class AppVoiceNotePlayer extends StatelessWidget {
  const AppVoiceNotePlayer({super.key, required this.loadUrl, this.seconds});

  final Future<String> Function() loadUrl;
  final int? seconds;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VoiceNotePlayerCubit(loadUrl),
      child: BlocConsumer<VoiceNotePlayerCubit, VoiceNotePlayerState>(
        listenWhen: (_, now) => now.messageKey != null,
        listener: (context, state) =>
            context.showAppMessage(state.messageKey!.tr()),
        builder: (context, state) => _VoiceNoteRow(
          isPlaying: state.isPlaying,
          seconds: seconds,
          onPlayPressed: context.read<VoiceNotePlayerCubit>().togglePlay,
        ),
      ),
    );
  }
}

class _VoiceNoteRow extends StatelessWidget {
  const _VoiceNoteRow({
    required this.isPlaying,
    required this.seconds,
    required this.onPlayPressed,
    this.onDeletePressed,
  });

  final bool isPlaying;
  final int? seconds;
  final VoidCallback onPlayPressed;
  final VoidCallback? onDeletePressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final length = seconds;
    return Row(
      children: [
        AppRoundIconButton(
          icon: isPlaying ? AppIcons.squareStop : AppIcons.play,
          semanticLabel: isPlaying
              ? LocaleKeys.commonVoiceStop.tr()
              : LocaleKeys.commonVoicePlay.tr(),
          isOnCard: true,
          isFilled: true,
          onPressed: onPlayPressed,
        ),
        Gap.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(LocaleKeys.commonVoiceTitle.tr(),
                  style: AppTextStyles.rowTitle.tint(palette.text)),
              if (length != null)
                Text(formatVoiceSeconds(length),
                    style: AppTextStyles.secondary.tint(palette.textSecondary)),
            ],
          ),
        ),
        if (onDeletePressed != null)
          AppRoundIconButton(
            icon: AppIcons.trash2,
            semanticLabel: LocaleKeys.commonVoiceDelete.tr(),
            isOnCard: true,
            onPressed: onDeletePressed,
          ),
      ],
    );
  }
}
