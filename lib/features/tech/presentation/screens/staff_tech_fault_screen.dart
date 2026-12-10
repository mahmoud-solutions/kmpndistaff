import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/usecases/report_fault.dart';
import '../backend/tech_backend_texts.dart';
import '../widgets/tech_fault/tech_fault_body.dart';

/// «الإبلاغ عن عطل» with a backend: `report_fault` becomes a work order
/// for the right trade.
class StaffTechFaultScreen extends StatefulWidget {
  const StaffTechFaultScreen({super.key});

  @override
  State<StaffTechFaultScreen> createState() => _StaffTechFaultScreenState();
}

class _StaffTechFaultScreenState extends State<StaffTechFaultScreen> {
  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  int _typeIndex = 0;
  bool _isUrgent = false;

  @override
  void dispose() {
    _placeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.techFaultTitle.tr()),
        body: TechFaultBody(
          types: [
            LocaleKeys.techFaultPipes.tr(),
            LocaleKeys.techFaultElectricity.tr(),
            LocaleKeys.techFaultDamage.tr(),
          ],
          initialPlace: '',
          onTypeChanged: (index) => _typeIndex = index,
          placeController: _placeController,
          descriptionController: _descriptionController,
          onUrgentChanged: (value) => _isUrgent = value,
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.techFaultHint.tr(),
          primary: AppPrimaryButton(
            label: LocaleKeys.techFaultSend.tr(),
            icon: AppIcons.send,
            isLoading: isBusy,
            onPressed: () {
              final place = _placeController.text.trim();
              final description = _descriptionController.text.trim();
              if (place.isEmpty || description.isEmpty) {
                context.showAppMessage(LocaleKeys.techBackendTypeFault.tr());
                return;
              }
              send(
                () => StaffCompound.run(
                  (compoundId) => serviceLocator<ReportFault>()(
                    ReportFaultParams(
                      compoundId: compoundId,
                      trade: TechBackendTexts.faultTrades[_typeIndex],
                      place: place,
                      description: description,
                      urgent: _isUrgent,
                    ),
                  ),
                ),
                onSuccess: (_) {
                  context.showAppMessage(LocaleKeys.techBackendFaultSent.tr());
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
