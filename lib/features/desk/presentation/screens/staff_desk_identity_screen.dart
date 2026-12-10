import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../gate/presentation/widgets/gate_backend/gate_resident_picker_sheet_widget.dart';
import '../../domain/entities/desk_backend_entities.dart';
import '../../domain/usecases/get_desk_unit_household.dart';
import '../../domain/usecases/hand_over_found_item.dart';
import '../../domain/usecases/verify_identity_hint.dart';
import '../desk_routes.dart';
import '../widgets/staff_desk_identity/staff_desk_household_sheet_widget.dart';
import '../widgets/staff_desk_identity/staff_desk_identity_body.dart';

class StaffDeskIdentityScreen extends StatefulWidget {
  const StaffDeskIdentityScreen({super.key, this.foundItem});

  final DeskFoundItemRowEntity? foundItem;

  @override
  State<StaffDeskIdentityScreen> createState() =>
      _StaffDeskIdentityScreenState();
}

class _StaffDeskIdentityScreenState extends State<StaffDeskIdentityScreen> {
  final TextEditingController _residentController = TextEditingController();
  final TextEditingController _last4Controller = TextEditingController();
  final TextEditingController _birthYearController = TextEditingController();
  int? _profileId;
  bool? _isMatched;

  @override
  void dispose() {
    _residentController.dispose();
    _last4Controller.dispose();
    _birthYearController.dispose();
    super.dispose();
  }

  Future<void> _pickResident() async {
    final unitId = widget.foundItem?.reportUnitId;
    if (unitId != null) {
      final result = await serviceLocator<GetDeskUnitHousehold>()(unitId);
      if (!mounted) return;
      final members = result.getOrElse((_) => const []);
      if (members.isNotEmpty) {
        showAppFloatingSheet<void>(
          context,
          builder: (sheetContext) => StaffDeskHouseholdSheetWidget(
            members: members,
            onMemberPicked: (member) {
              Navigator.pop(sheetContext);
              setState(() {
                _profileId = member.profileId;
                _isMatched = null;
                _residentController.text = member.name;
              });
            },
          ),
        );
        return;
      }
      result.match(context.showFailureMessage, (_) {});
    }
    if (!mounted) return;
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GateResidentPickerSheetWidget(
        onPicked: (match) {
          Navigator.pop(sheetContext);
          setState(() {
            _profileId = match.profileId;
            _isMatched = null;
            _residentController.text =
                [match.name, match.unitName].whereType<String>().join('، ');
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final foundItem = widget.foundItem;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.deskBackendIdentityCheck.tr()),
        body: StaffDeskIdentityBody(
          residentController: _residentController,
          last4Controller: _last4Controller,
          birthYearController: _birthYearController,
          onPickResidentPressed: _pickResident,
          isMatched: _isMatched,
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.deskIdentityHint.tr(),
          secondary: foundItem != null && _isMatched == true
              ? AppSecondaryButton(
                  label: LocaleKeys.deskIdentityNoMatch.tr(),
                  icon: AppIcons.x,
                  onPressed: () => context.pop(),
                )
              : null,
          primary: foundItem != null && _isMatched == true
              ? AppPrimaryButton(
                  label: LocaleKeys.deskIdentityHandOver.tr(),
                  icon: AppIcons.check,
                  isLoading: isBusy,
                  onPressed: () {
                    final profileId = _profileId;
                    final last4 = _last4Controller.text.trim();
                    final birthYear =
                        int.tryParse(_birthYearController.text.trim());
                    if (profileId == null || birthYear == null) return;
                    send(
                      () => serviceLocator<HandOverFoundItem>()(
                        HandOverFoundItemParams(
                          foundItemId: foundItem.id,
                          toProfileId: profileId,
                          last4: last4,
                          birthYear: birthYear,
                        ),
                      ),
                      onSuccess: (_) {
                        context.showAppMessage(
                            LocaleKeys.deskBackendHandOverDone.tr());
                        context.go(DeskRoutes.lost);
                      },
                    );
                  },
                )
              : AppPrimaryButton(
                  label: LocaleKeys.deskBackendIdentityVerifyButton.tr(),
                  icon: AppIcons.shieldCheck,
                  isLoading: isBusy,
                  onPressed: () {
                    final profileId = _profileId;
                    final last4 = _last4Controller.text.trim();
                    final birthYear =
                        int.tryParse(_birthYearController.text.trim());
                    if (profileId == null ||
                        profileId == 0 ||
                        last4.length != 4 ||
                        birthYear == null) {
                      context.showAppMessage(
                          LocaleKeys.deskBackendIdentityFillRequired.tr());
                      return;
                    }
                    send<bool>(
                      () => serviceLocator<VerifyIdentityHint>()(
                        VerifyIdentityHintParams(
                          profileId: profileId,
                          last4: last4,
                          birthYear: birthYear,
                        ),
                      ),
                      onSuccess: (matched) {
                        setState(() => _isMatched = matched);
                        context.showAppMessage(matched
                            ? LocaleKeys.deskBackendIdentityMatched.tr()
                            : LocaleKeys.deskBackendIdentityNotMatched.tr());
                      },
                    );
                  },
                ),
        ),
      ),
    );
  }
}
