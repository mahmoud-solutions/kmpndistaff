import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_dark_notice_row.dart';
import 'security_new_incident_chips_field_widget.dart';
import 'security_new_incident_details_card_widget.dart';

class SecurityNewIncidentBody extends StatelessWidget {
  const SecurityNewIncidentBody({
    super.key,
    required this.types,
    required this.presets,
    required this.duplicateLine,
    required this.initialPlace,
    this.onViewDuplicatePressed,
    this.onTypeSelected,
    this.onPresetSelected,
    this.placeController,
    this.onPlacePressed,
    this.detailsController,
    this.showDuplicateNotice = true,
    this.photos = const [],
    this.onAttachPhotoPressed,
    this.onRemovePhoto,
    this.initialNotify = false,
    this.onNotifyChanged,
  });

  final List<String> types;
  final List<String> presets;
  final String duplicateLine;
  final String initialPlace;
  final VoidCallback? onViewDuplicatePressed;
  final ValueChanged<int>? onTypeSelected;
  final ValueChanged<int>? onPresetSelected;
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;
  final TextEditingController? detailsController;
  final bool showDuplicateNotice;
  final List<Uint8List> photos;
  final VoidCallback? onAttachPhotoPressed;
  final ValueChanged<int>? onRemovePhoto;
  final bool initialNotify;
  final ValueChanged<bool>? onNotifyChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SecurityNewIncidentChipsFieldWidget(
            label: LocaleKeys.securityNewIncidentType.tr(),
            options: types,
            onSelected: onTypeSelected),
        if (presets.isNotEmpty) ...[
          Gap.h16,
          SecurityNewIncidentChipsFieldWidget(
              label: LocaleKeys.securityNewIncidentWhatHappened.tr(),
              options: presets,
              onSelected: onPresetSelected),
        ],
        Gap.h16,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDuplicateNotice) ...[
                AppDarkNoticeRow(
                  icon: AppIcons.copy,
                  title: LocaleKeys.securityNewIncidentDuplicateTitle.tr(),
                  line: duplicateLine,
                  actionLabel: LocaleKeys.commonView.tr(),
                  onActionPressed: onViewDuplicatePressed,
                ),
                Gap.h12,
              ],
              SecurityNewIncidentDetailsCardWidget(
                initialPlace: initialPlace,
                placeController: placeController,
                onPlacePressed: onPlacePressed,
                detailsController: detailsController,
                photos: photos,
                onAttachPhotoPressed: onAttachPhotoPressed,
                onRemovePhoto: onRemovePhoto,
                initialNotify: initialNotify,
                onNotifyChanged: onNotifyChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
