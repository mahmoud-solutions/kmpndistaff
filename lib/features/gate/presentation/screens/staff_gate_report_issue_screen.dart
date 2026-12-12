import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/gate_incident_type.dart';
import '../../domain/usecases/report_incident.dart';
import '../backend/gate_backend_context.dart';
import '../widgets/gate_report_issue/gate_report_issue_actions_widget.dart';
import '../widgets/gate_report_issue/gate_report_issue_body.dart';

/// «الإبلاغ عن مشكلة» with a backend: `report_incident` at the guard's
/// post, with up to three photos; the report reaches the security
/// supervisor.
class StaffGateReportIssueScreen extends StatefulWidget {
  const StaffGateReportIssueScreen({super.key});

  @override
  State<StaffGateReportIssueScreen> createState() =>
      _StaffGateReportIssueScreenState();
}

class _StaffGateReportIssueScreenState
    extends State<StaffGateReportIssueScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  int _issueIndex = 0;
  final List<Uint8List> _photos = [];

  static const int _maxPhotos = 3;

  /// The design's choices and the server's type for each.
  static const List<GateIncidentType> _types = [
    GateIncidentType.otherProblem,
    GateIncidentType.damage,
    GateIncidentType.suspiciousPerson,
    GateIncidentType.otherProblem,
  ];

  List<AppChoiceData> get _issues => [
        AppChoiceData(
          icon: AppIcons.doorOpen,
          title: LocaleKeys.gateReportOpenDoor.tr(),
          line: LocaleKeys.gateReportOpenDoorLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.lightbulbOff,
          title: LocaleKeys.gateReportLightOut.tr(),
          line: LocaleKeys.gateReportLightOutLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.eye,
          title: LocaleKeys.gateReportSuspicious.tr(),
          line: LocaleKeys.gateReportSuspiciousLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleEllipsis,
          title: LocaleKeys.gateReportOther.tr(),
          line: LocaleKeys.gateReportOtherLine.tr(),
        ),
      ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  /// Takes a photo with the camera; where there is no camera (a simulator)
  /// it falls back to the photo library.
  Future<void> _attachPhoto() async {
    if (_photos.length >= _maxPhotos) {
      context.showAppMessage(LocaleKeys.gateReportPhotoLimit.tr());
      return;
    }
    final picker = ImagePicker();
    XFile? photo;
    try {
      photo = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 70,
      );
    } catch (_) {
      try {
        photo = await picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1600,
          imageQuality: 70,
        );
      } catch (_) {
        if (mounted) {
          context.showAppMessage(LocaleKeys.gateReportPhotoFailed.tr());
        }
        return;
      }
    }
    if (photo == null) return;
    final bytes = await photo.readAsBytes();
    if (!mounted) return;
    setState(() => _photos.add(bytes));
  }

  @override
  Widget build(BuildContext context) {
    final issues = _issues;
    final place = GateBackendContext.gateName ?? LocaleKeys.gateGateName.tr();
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.gateReportTitle.tr()),
        body: GateReportIssueBody(
          locationName: place,
          issues: issues,
          onIssueChanged: (index) => _issueIndex = index,
          descriptionController: _descriptionController,
          photos: _photos,
          onAttachPhotoPressed: isBusy ? null : _attachPhoto,
          onRemovePhoto: isBusy
              ? null
              : (index) => setState(() => _photos.removeAt(index)),
        ),
        pinned: GateReportIssueActionsWidget(
          supervisorName: LocaleKeys.rolesSecurityTitle.tr(),
          onSendPressed: isBusy
              ? null
              : () => send(
                    () => StaffCompound.run(
                      (compoundId) => serviceLocator<ReportIncident>()(
                        ReportIncidentParams(
                          compoundId: compoundId,
                          type: _types[_issueIndex],
                          place: place,
                          // The chosen issue is kept in words: the server
                          // types are broader than the design's choices.
                          description: [
                            issues[_issueIndex].title,
                            _descriptionController.text.trim(),
                          ].where((part) => part.isNotEmpty).join(': '),
                          gateId: GateBackendContext.gateId,
                          photos: List.of(_photos),
                        ),
                      ),
                    ),
                    onSuccess: (_) {
                      context.showAppMessage(
                          LocaleKeys.gateBackendReportSent.tr());
                      context.pop();
                    },
                  ),
        ),
      ),
    );
  }
}
