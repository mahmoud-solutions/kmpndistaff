import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/network/storage_files.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_letter_avatar.dart';
import '../../../../../core/widgets/app_voice_note.dart';
import '../../../domain/entities/shift_handover_entity.dart';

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
