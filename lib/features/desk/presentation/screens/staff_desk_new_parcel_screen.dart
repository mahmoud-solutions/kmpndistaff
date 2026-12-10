import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../gate/domain/entities/gate_resident_match_entity.dart';
import '../../../gate/presentation/widgets/gate_backend/gate_resident_picker_sheet_widget.dart';
import '../../domain/usecases/receive_parcel.dart';
import '../widgets/desk_new_parcel/desk_new_parcel_body.dart';

/// «استلام طرد» with a backend: pick the resident (`search_residents`),
/// the carrier and how it is delivered, then `receive_parcel`.
class StaffDeskNewParcelScreen extends StatefulWidget {
  const StaffDeskNewParcelScreen({super.key});

  @override
  State<StaffDeskNewParcelScreen> createState() =>
      _StaffDeskNewParcelScreenState();
}

class _StaffDeskNewParcelScreenState extends State<StaffDeskNewParcelScreen> {
  static const List<String> _carrierCodes = [
    'aramex',
    'bosta',
    'amazon',
    'other'
  ];
  static const List<String> _deliveryWays = ['staff', 'pickup', 'courier'];

  final TextEditingController _residentController = TextEditingController();
  GateResidentMatchEntity? _resident;
  int _carrierIndex = 1;
  int _deliveryIndex = 0;

  @override
  void dispose() {
    _residentController.dispose();
    super.dispose();
  }

  void _pickResident() {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GateResidentPickerSheetWidget(
        onPicked: (match) {
          Navigator.pop(sheetContext);
          setState(() {
            _resident = match;
            _residentController.text =
                [match.name, match.unitName].whereType<String>().join('، ');
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.deskHomeReceiveParcel.tr()),
        body: DeskNewParcelBody(
          initialResident: '',
          residentController: _residentController,
          onResidentFieldTapped: _pickResident,
          carriers: [
            LocaleKeys.deskSampleAramex.tr(),
            LocaleKeys.deskSampleBosta.tr(),
            LocaleKeys.deskSampleAmazon.tr(),
            LocaleKeys.deskSampleOther.tr(),
          ],
          initialCarrierIndex: _carrierIndex,
          onCarrierChanged: (index) => _carrierIndex = index,
          deliveryOptions: [
            AppChoiceData(
              icon: AppIcons.truck,
              title: LocaleKeys.deskNewParcelByCourier.tr(),
              line: LocaleKeys.deskNewParcelByCourierLine.tr(
                  namedArgs: {'name': LocaleKeys.deskBackendDeliveryTech.tr()}),
            ),
            AppChoiceData(
              icon: AppIcons.store,
              title: LocaleKeys.deskNewParcelPickup.tr(),
              line: LocaleKeys.deskNewParcelPickupLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.bike,
              title: LocaleKeys.deskNewParcelByDriver.tr(),
              line: LocaleKeys.deskNewParcelByDriverLine.tr(),
            ),
          ],
          onDeliveryChanged: (index) => _deliveryIndex = index,
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.deskNewParcelHint
              .tr(namedArgs: {'name': _resident?.name ?? ''}),
          primary: AppPrimaryButton(
            label: LocaleKeys.deskNewParcelSubmit.tr(),
            icon: AppIcons.packageCheck,
            isLoading: isBusy,
            onPressed: () {
              final resident = _resident;
              if (resident == null) {
                context
                    .showAppMessage(LocaleKeys.deskBackendChooseResident.tr());
                return;
              }
              send(
                () => serviceLocator<ReceiveParcel>()(ReceiveParcelParams(
                  unitId: resident.unitId,
                  residentProfileId:
                      resident.profileId == 0 ? null : resident.profileId,
                  carrier: _carrierCodes[_carrierIndex],
                  deliveryWay: _deliveryWays[_deliveryIndex],
                )),
                onSuccess: (_) {
                  context.showAppMessage(LocaleKeys.deskBackendReceived.tr());
                  context.pop();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
