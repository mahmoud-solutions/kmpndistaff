import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_choice_list.dart';
import '../../../../../core/widgets/app_section_header.dart';
import 'gate_report_issue_details_card_widget.dart';
import 'gate_report_issue_location_card_widget.dart';

class GateReportIssueBody extends StatelessWidget {
  const GateReportIssueBody({
    super.key,
    required this.locationName,
    required this.issues,
    this.onIssueChanged,
    this.descriptionController,
    this.photos = const [],
    this.onAttachPhotoPressed,
    this.onRemovePhoto,
  });

  final String locationName;
  final List<AppChoiceData> issues;
  final ValueChanged<int>? onIssueChanged;
  final TextEditingController? descriptionController;
  final List<Uint8List> photos;
  final VoidCallback? onAttachPhotoPressed;
  final ValueChanged<int>? onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateReportIssueLocationCardWidget(locationName: locationName),
          AppSectionHeader(title: LocaleKeys.gateReportQuestion.tr()),
          AppChoiceList(choices: issues, onChanged: onIssueChanged),
          Gap.h12,
          GateReportIssueDetailsCardWidget(
            descriptionController: descriptionController,
            photos: photos,
            onAttachPhotoPressed: onAttachPhotoPressed,
            onRemovePhoto: onRemovePhoto,
          ),
        ],
      ),
    );
  }
}
