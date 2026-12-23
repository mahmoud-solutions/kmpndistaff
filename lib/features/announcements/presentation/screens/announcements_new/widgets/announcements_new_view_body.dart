import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/helpers/helper_functions.dart';
import '../../../../../../core/helpers/pick_photo.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/theme/app_text_styles.dart';
import '../../../../../../core/widgets/app_card.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_note_field.dart';
import '../../../../../../core/widgets/app_text_field.dart';
import '../../../../domain/entities/announcement_audience_entity.dart';
import '../../../../helpers/announcements_helpers.dart';
import '../../../announcements_routes.dart';
import '../../../manger/cubits/announcements_new_cubit/announcements_new_cubit.dart';
import '../../../manger/cubits/announcements_new_cubit/announcements_new_state.dart';
import 'announcements_new_photo_widget.dart';
import 'announcements_new_type_chips_widget.dart';
import 'announcements_new_when_sheet_widget.dart';

class AnnouncementsNewViewBody extends StatelessWidget {
  const AnnouncementsNewViewBody({super.key});

  Future<void> _pickAudience(BuildContext context) async {
    final cubit = context.read<AnnouncementsNewCubit>();
    final audience = await context.push<AnnouncementAudienceEntity>(
      AnnouncementsRoutes.audience,
      extra: cubit.state.audience,
    );
    if (audience != null) cubit.putAudience(audience);
  }

  Future<void> _pickWhen(BuildContext context) async {
    final cubit = context.read<AnnouncementsNewCubit>();
    final whenKind = await showAppFloatingSheet<String>(
      context,
      builder: (sheetContext) => AnnouncementsNewWhenSheetWidget(
        selectedWhenKind: cubit.state.whenKind,
        onWhenSelected: (kind) => Navigator.pop(sheetContext, kind),
      ),
    );
    if (whenKind == null || !context.mounted) return;
    if (whenKind == 'now') {
      cubit.putWhen(whenKind: whenKind);
      return;
    }
    final now = DateTime.now();
    var day = DateUtils.dateOnly(now);
    if (whenKind == 'custom') {
      final pickedDay = await showDatePicker(
        context: context,
        initialDate: day,
        firstDate: day,
        lastDate: day.add(const Duration(days: 365)),
      );
      if (pickedDay == null || !context.mounted) return;
      day = pickedDay;
    }
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
    );
    if (pickedTime == null) return;
    cubit.putWhen(
      whenKind: whenKind,
      sendAt: getAnnouncementSendAt(day: day, time: pickedTime),
    );
  }

  Future<void> _attachPhoto(BuildContext context) async {
    final photoBytes = await attachPhoto(context);
    if (photoBytes != null && context.mounted) {
      context.read<AnnouncementsNewCubit>().putPhoto(photoBytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AnnouncementsNewCubit>();
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    return BlocBuilder<AnnouncementsNewCubit, AnnouncementsNewState>(
      builder: (context, state) => Padding(
        padding: AppSpace.screenHorizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(LocaleKeys.announcementsNewType.tr(),
                      style: AppTextStyles.label.tint(palette.textSecondary)),
                  Gap.h8,
                  AnnouncementsNewTypeChipsWidget(
                    selectedTypeCode: state.typeCode,
                    onTypeSelected: cubit.selectType,
                  ),
                  Gap.h16,
                  AppTextField(
                    label: LocaleKeys.announcementsNewTitleField.tr(),
                    icon: AppIcons.typeIcon,
                    controller: cubit.titleController,
                  ),
                  Gap.h16,
                  AppNoteField(
                    label: LocaleKeys.announcementsNewText.tr(),
                    controller: cubit.bodyController,
                    isOnCard: true,
                  ),
                ],
              ),
            ),
            Gap.h12,
            Text(LocaleKeys.announcementsComposePhoto.tr(),
                style: AppTextStyles.label.tint(palette.textSecondary)),
            Gap.h8,
            AnnouncementsNewPhotoWidget(
              photoBytes: state.photoBytes,
              onAddPhotoPressed: () => _attachPhoto(context),
              onDeletePhotoPressed: cubit.deletePhoto,
            ),
            Gap.h12,
            AppListRowCard(
              icon: getAudienceKindIcon(state.audience.kind),
              title: LocaleKeys.announcementsNewAudience.tr(),
              subtitle: state.audience.memberCount > 0
                  ? '${state.audience.label} · '
                      '${getMembersCountText(state.audience.memberCount)}'
                  : state.audience.label,
              onTap: () => _pickAudience(context),
            ),
            Gap.h8,
            AppListRowCard(
              icon: getAnnouncementWhenIcon(state.whenKind),
              title: LocaleKeys.announcementsNewWhen.tr(),
              subtitle: getAnnouncementWhenText(
                whenKind: state.whenKind,
                sendAt: state.sendAt,
                languageCode: languageCode,
              ),
              onTap: () => _pickWhen(context),
            ),
            Gap.h24,
          ],
        ),
      ),
    );
  }
}
