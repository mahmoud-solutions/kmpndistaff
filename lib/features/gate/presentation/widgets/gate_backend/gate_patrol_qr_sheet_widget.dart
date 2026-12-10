import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_flashlight_button.dart';
import '../../../../../core/widgets/app_floating_sheet_frame.dart';
import '../../../../../core/widgets/app_qr_camera.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class GatePatrolQrSheetWidget extends StatefulWidget {
  const GatePatrolQrSheetWidget({
    super.key,
    required this.onCodeScanned,
    required this.onManualEntryPressed,
  });

  final ValueChanged<String> onCodeScanned;
  final VoidCallback onManualEntryPressed;

  @override
  State<GatePatrolQrSheetWidget> createState() =>
      _GatePatrolQrSheetWidgetState();
}

class _GatePatrolQrSheetWidgetState extends State<GatePatrolQrSheetWidget> {
  final MobileScannerController _camera = AppQrCamera.newController();
  bool _handled = false;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _onCode(String code) {
    if (_handled) return;
    _handled = true;
    _camera.stop();
    widget.onCodeScanned(code);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppFloatingSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  LocaleKeys.gateBackendPatrolScanQr.tr(),
                  style: AppTextStyles.title.tint(palette.text),
                ),
              ),
              AppFlashlightButton(onChanged: (_) => _camera.toggleTorch()),
            ],
          ),
          Gap.h8,
          Text(
            LocaleKeys.gateBackendPatrolScanHint.tr(),
            style: AppTextStyles.secondary.tint(palette.textSecondary),
          ),
          Gap.h16,
          SizedBox(
            height: AppSizes.scanFrame,
            child: ClipRRect(
              borderRadius: AppRadii.cardAll,
              child: AppQrCamera(controller: _camera, onCode: _onCode),
            ),
          ),
          Gap.h16,
          AppSecondaryButton(
            label: LocaleKeys.gateBackendPatrolEnterCode.tr(),
            icon: AppIcons.keyboard,
            onPressed: widget.onManualEntryPressed,
          ),
        ],
      ),
    );
  }
}
