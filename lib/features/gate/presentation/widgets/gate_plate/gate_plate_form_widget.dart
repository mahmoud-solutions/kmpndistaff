import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../domain/entities/gate_plate_entity.dart';
import 'gate_plate_entry_card_widget.dart';
import 'gate_plate_recent_plates_widget.dart';

class GatePlateFormWidget extends StatefulWidget {
  const GatePlateFormWidget(
      {super.key,
      required this.recentPlates,
      this.onCameraPressed,
      this.lettersController,
      this.digitsController});

  final List<GatePlateEntity> recentPlates;
  final VoidCallback? onCameraPressed;

  /// Given by the screen when it checks the plate; else kept here.
  final TextEditingController? lettersController;
  final TextEditingController? digitsController;

  @override
  State<GatePlateFormWidget> createState() => _GatePlateFormWidgetState();
}

class _GatePlateFormWidgetState extends State<GatePlateFormWidget> {
  late final TextEditingController _ownLetters = TextEditingController();
  late final TextEditingController _ownDigits = TextEditingController();

  TextEditingController get _lettersController =>
      widget.lettersController ?? _ownLetters;

  TextEditingController get _digitsController =>
      widget.digitsController ?? _ownDigits;

  void _fillPlate(GatePlateEntity plate) {
    _lettersController.text = plate.letters;
    _digitsController.text = plate.digits;
  }

  @override
  void dispose() {
    _ownLetters.dispose();
    _ownDigits.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GatePlateEntryCardWidget(
            lettersController: _lettersController,
            digitsController: _digitsController,
            onCameraPressed: widget.onCameraPressed,
          ),
          AppSectionHeader(title: LocaleKeys.gatePlateRecent.tr()),
          GatePlateRecentPlatesWidget(
              plates: widget.recentPlates, onPlateSelected: _fillPlate),
        ],
      ),
    );
  }
}
