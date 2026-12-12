import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/helpers/phone_call.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_resident_entity.dart';
import '../../domain/entities/gate_resident_match_entity.dart';
import '../../domain/entities/gate_walkin_entities.dart';
import '../../domain/usecases/get_recent_walkin_visitors.dart';
import '../../domain/usecases/request_walkin.dart';
import '../backend/gate_backend_context.dart';
import '../backend/gate_walkin_session.dart';
import '../gate_routes.dart';
import '../widgets/gate_backend/gate_resident_picker_sheet_widget.dart';
import '../widgets/gate_walk_in/gate_walk_in_body.dart';
import '../widgets/gate_walk_in/gate_walk_in_send_actions_widget.dart';

/// «زائر جديد» with a backend: search for the resident (`search_residents`), type
/// the visitor's name (earlier visitors as chips, `recent_walkin_visitors`)
/// and send `request_walkin`; the waiting screen follows the answer.
class StaffGateWalkInScreen extends StatefulWidget {
  const StaffGateWalkInScreen({super.key});

  @override
  State<StaffGateWalkInScreen> createState() => _StaffGateWalkInScreenState();
}

class _StaffGateWalkInScreenState extends State<StaffGateWalkInScreen> {
  final TextEditingController _visitorNameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  GateResidentMatchEntity? _resident;
  List<String> _previousVisitors = const [];

  @override
  void dispose() {
    _visitorNameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _pickResident() {
    if (!mounted) return;
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GateResidentPickerSheetWidget(
        onPicked: (match) {
          Navigator.pop(sheetContext);
          setState(() {
            _resident = match;
            _previousVisitors = const [];
          });
          _loadPreviousVisitors(match.unitId);
        },
      ),
    );
  }

  Future<void> _loadPreviousVisitors(int unitId) async {
    final result = await serviceLocator<GetRecentWalkinVisitors>()(unitId);
    if (!mounted) return;
    result.match((_) {}, (names) => setState(() => _previousVisitors = names));
  }

  Future<void> _callResident() async {
    final resident = _resident;
    if (resident == null) return;
    final phone = resident.maskedPhone;
    if (phone == null || phone.trim().isEmpty) {
      context.showAppMessage(LocaleKeys.gateBackendNoPhone.tr());
      return;
    }
    if (isMaskedPhone(phone)) {
      context.showAppMessage(LocaleKeys.gateBackendPhoneHidden.tr());
      return;
    }
    final opened = await callPhoneNumber(phone);
    if (!opened && mounted) {
      context.showAppMessage(LocaleKeys.gateBackendCallFailed.tr());
    }
  }

  GateResidentEntity get _residentToShow {
    final resident = _resident;
    if (resident == null) {
      final title = LocaleKeys.gateBackendChooseResident.tr();
      return GateResidentEntity(
        letter: firstLetter(title),
        name: title,
        line: LocaleKeys.gateBackendChooseResidentLine.tr(),
      );
    }
    return GateResidentEntity(
      letter: firstLetter(resident.name),
      name: resident.name,
      line: resident.unitName ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final resident = _residentToShow;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.gateWalkInTitle.tr()),
        body: GateWalkInBody(
          resident: resident,
          previousVisitors: _previousVisitors,
          visitorNameController: _visitorNameController,
          noteController: _noteController,
          onChangeResidentPressed: _pickResident,
          onCallResidentPressed: _callResident,
          isResidentChosen: _resident != null,
        ),
        pinned: GateWalkInSendActionsWidget(
          residentName: resident.name,
          explanation: _resident == null
              ? LocaleKeys.gateBackendSendHintNoResident.tr()
              : null,
          onSendPressed: () {
            final resident = _resident;
            final visitorName = _visitorNameController.text.trim();
            if (resident == null) {
              context.showAppMessage(
                  LocaleKeys.gateBackendChooseResidentFirst.tr());
              return;
            }
            if (visitorName.isEmpty) {
              context
                  .showAppMessage(LocaleKeys.gateBackendTypeVisitorName.tr());
              return;
            }
            send(
              () => GateBackendContext.withGate(
                (gateId) => serviceLocator<RequestWalkin>()(
                  RequestWalkinParams(
                    gateId: gateId,
                    unitId: resident.unitId,
                    visitorName: visitorName,
                    hostProfileId:
                        resident.profileId == 0 ? null : resident.profileId,
                    note: _noteController.text,
                  ),
                ),
              ),
              onSuccess: (GateWalkinRequestEntity request) =>
                  context.pushReplacement(
                GateRoutes.waiting,
                extra: GateWalkinSession(
                  request: request,
                  visitorName: visitorName,
                  resident: resident,
                  note: _noteController.text.trim(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
