import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/location/location_choice.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/usecases/declare_emergency.dart';
import '../backend/emergency_backend_texts.dart';
import '../emergency_routes.dart';
import '../widgets/emergency_declare/emergency_declare_body.dart';

/// «إعلان حالة طوارئ» with a backend: after the confirmation sheet,
/// `declare_emergency` locks every gate.
class StaffEmergencyDeclareScreen extends StatefulWidget {
  const StaffEmergencyDeclareScreen({super.key});

  @override
  State<StaffEmergencyDeclareScreen> createState() =>
      _StaffEmergencyDeclareScreenState();
}

class _StaffEmergencyDeclareScreenState
    extends State<StaffEmergencyDeclareScreen> {
  final TextEditingController _placeController = TextEditingController();
  late final TextEditingController _messageController = TextEditingController(
      text: LocaleKeys.emergencyDeclareMessageDefault.tr());
  int _kindIndex = 0;
  bool _pausePasses = true;

  @override
  void dispose() {
    _placeController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  List<AppChoiceData> get _types => [
        AppChoiceData(
          icon: AppIcons.flame,
          title: LocaleKeys.emergencyDeclareFire.tr(),
          line: LocaleKeys.emergencyDeclareFireLine.tr(),
        ),
        AppChoiceData(
            icon: AppIcons.wind,
            title: LocaleKeys.emergencyDeclareGas.tr(),
            line: LocaleKeys.emergencyDeclareGasLine.tr()),
        AppChoiceData(
          icon: AppIcons.shieldAlert,
          title: LocaleKeys.emergencyDeclareThreat.tr(),
          line: LocaleKeys.emergencyDeclareThreatLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleEllipsis,
          title: LocaleKeys.emergencyDeclareOther.tr(),
          line: LocaleKeys.emergencyDeclareOtherLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.emergencyDeclareTitle.tr()),
        body: EmergencyDeclareBody(
          types: _types,
          initialPlace: '',
          initialMessage: _messageController.text,
          onTypeChanged: (index) => _kindIndex = index,
          placeController: _placeController,
          onPlacePressed: () =>
              chooseLocationInto(context, _placeController),
          messageController: _messageController,
          onStopPassesChanged: (value) => _pausePasses = value,
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.emergencyDeclareHint.tr(),
          primary: AppPrimaryButton(
            label: LocaleKeys.emergencyDeclareButton.tr(),
            icon: AppIcons.siren,
            isLoading: isBusy,
            onPressed: () async {
              final place = _placeController.text.trim();
              final message = _messageController.text.trim();
              if (place.isEmpty || message.isEmpty) {
                context.showAppMessage(
                    LocaleKeys.emergencyBackendTypePlaceAndMessage.tr());
                return;
              }
              final isConfirmed = await showAppConfirmSheet(
                context,
                icon: AppIcons.siren,
                title: LocaleKeys.emergencyDeclareConfirmTitle.tr(),
                message: LocaleKeys.emergencyDeclareConfirmLine.tr(),
                confirmLabel: LocaleKeys.emergencyDeclareConfirm.tr(),
                confirmIcon: AppIcons.siren,
              );
              if (!isConfirmed || !context.mounted) return;
              await send(
                () => StaffCompound.run(
                  (compoundId) => serviceLocator<DeclareEmergency>()(
                    DeclareEmergencyParams(
                      compoundId: compoundId,
                      kind: EmergencyBackendTexts.kindCodes[_kindIndex],
                      place: place,
                      message: message,
                      pausePasses: _pausePasses,
                    ),
                  ),
                ),
                onSuccess: (String _) {
                  context
                      .showAppMessage(LocaleKeys.emergencyBackendDeclared.tr());
                  context.pushReplacement(EmergencyRoutes.active);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
