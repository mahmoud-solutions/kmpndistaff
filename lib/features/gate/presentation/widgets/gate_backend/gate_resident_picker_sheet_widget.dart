import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/di/service_locator.dart';
import '../../../../../core/errors/failure_message.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_floating_sheet_frame.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_loading_spinner.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../domain/entities/gate_resident_match_entity.dart';
import '../../../domain/usecases/search_residents.dart';
import '../../backend/gate_backend_context.dart';

/// «تغيير الساكن»: search residents by name or unit (`search_residents`)
/// and pick the one the visitor came for.
class GateResidentPickerSheetWidget extends StatefulWidget {
  const GateResidentPickerSheetWidget({super.key, required this.onPicked});

  final ValueChanged<GateResidentMatchEntity> onPicked;

  @override
  State<GateResidentPickerSheetWidget> createState() =>
      _GateResidentPickerSheetWidgetState();
}

class _GateResidentPickerSheetWidgetState
    extends State<GateResidentPickerSheetWidget> {
  Timer? _debounce;
  List<GateResidentMatchEntity> _matches = const [];
  String? _message;
  bool _isSearching = false;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(query));
  }

  Future<void> _search(String query) async {
    if (query.trim().length < 2) {
      setState(() {
        _matches = const [];
        _message = LocaleKeys.gateBackendTypeToSearch.tr();
      });
      return;
    }
    setState(() => _isSearching = true);
    final result = await GateBackendContext.withCompound(
      (compoundId) => serviceLocator<SearchResidents>()(
        SearchResidentsParams(compoundId: compoundId, query: query),
      ),
    );
    if (!mounted) return;
    setState(() {
      _isSearching = false;
      result.match(
        (failure) {
          _matches = const [];
          _message = failure.toLocalizedMessage();
        },
        (matches) {
          _matches = matches;
          _message = matches.isEmpty ? LocaleKeys.commonNoResults.tr() : null;
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppFloatingSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.gateBackendChooseResident.tr(),
              style: AppTextStyles.title.tint(palette.text)),
          Gap.h16,
          AppTextField(
            icon: AppIcons.search,
            hint: LocaleKeys.gateSearchHint.tr(),
            autofocus: true,
            onChanged: _onQueryChanged,
          ),
          Gap.h16,
          if (_isSearching)
            const Center(child: AppLoadingSpinner())
          else if (_message != null)
            Text(_message!,
                style: AppTextStyles.secondary.tint(palette.textSecondary),
                textAlign: TextAlign.center)
          else
            for (var i = 0; i < _matches.length; i++) ...[
              if (i > 0) Gap.h8,
              AppListRowCard(
                letter: firstLetter(_matches[i].name),
                title: _matches[i].name,
                subtitle: _matches[i].unitName ?? '',
                onTap: () => widget.onPicked(_matches[i]),
              ),
            ],
        ],
      ),
    );
  }
}
