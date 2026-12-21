import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/network/storage_files.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_card.dart';
import '../../../../../../core/widgets/app_info_line.dart';
import '../../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_photo_viewer_screen.dart';
import '../../../../domain/entities/desk_backend_entities.dart';
import '../../../../helpers/desk_lost_helpers.dart';

class DeskLostItemDetailViewBody extends StatelessWidget {
  const DeskLostItemDetailViewBody({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  @override
  Widget build(BuildContext context) {
    final photoPath = item.photoPath;
    final lines = [
      if (item.description case final description? when description.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.pencil,
          label: LocaleKeys.deskFoundItemDescription.tr(),
          value: description,
        ),
      if (item.foundAtPlace case final place? when place.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.mapPin,
          label: LocaleKeys.deskFoundItemWhereFound.tr(),
          value: place,
        ),
      if (item.storagePlace case final place? when place.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.archive,
          label: LocaleKeys.deskFoundItemWhereKept.tr(),
          value: place,
        ),
    ];
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < lines.length; index++) ...[
                  if (index > 0) Gap.h12,
                  AppInfoLine(data: lines[index]),
                ],
              ],
            ),
          ),
          if (photoPath != null) ...[
            Gap.h12,
            AppListRowCard(
              icon: AppIcons.camera,
              title: LocaleKeys.deskLostItemViewPhoto.tr(),
              onTap: () => openPhotoViewer(context,
                  bucket: StorageFiles.foundItems, paths: [photoPath]),
            ),
          ],
          if (item.hasMatch) ...[
            Gap.h12,
            AppListRowCard(
              icon: AppIcons.search,
              title: LocaleKeys.deskLostItemMaybeMatches.tr(),
              subtitle: getJoinedText([item.reporterName, item.reportUnitName]),
              showsChevron: false,
            ),
          ],
        ],
      ),
    );
  }
}
