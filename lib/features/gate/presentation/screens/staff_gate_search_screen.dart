import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../domain/entities/gate_resident_entity.dart';
import '../../domain/entities/gate_resident_match_entity.dart';
import '../../domain/entities/gate_search_section_entity.dart';
import '../../domain/usecases/search_residents.dart';
import '../backend/gate_backend_context.dart';
import '../widgets/gate_search/gate_search_body.dart';

/// Resident search with a backend (`search_residents`): the residents
/// found, then each one's family and the people registered under them.
class StaffGateSearchScreen extends StatefulWidget {
  const StaffGateSearchScreen({super.key});

  @override
  State<StaffGateSearchScreen> createState() => _StaffGateSearchScreenState();
}

class _StaffGateSearchScreenState extends State<StaffGateSearchScreen> {
  Timer? _debounce;
  List<GateResidentMatchEntity> _matches = const [];
  String _message = LocaleKeys.gateBackendTypeToSearch.tr();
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
          _message = LocaleKeys.commonNoResults.tr();
        },
      );
    });
  }

  List<GateSearchSectionEntity> get _sections {
    if (_matches.isEmpty) return const [];
    return [
      GateSearchSectionEntity(
        title: LocaleKeys.gateSearchResidentsSection.tr(),
        people: [
          for (final match in _matches)
            GateResidentEntity(
              letter: firstLetter(match.name),
              name: match.name,
              line: [match.unitName, match.maskedPhone]
                  .whereType<String>()
                  .join('، '),
            ),
        ],
      ),
      for (final match in _matches)
        if (match.household.isNotEmpty)
          GateSearchSectionEntity(
            title: LocaleKeys.gateSearchFamilySection
                .tr(namedArgs: {'name': match.name}),
            people: [
              for (final person in match.household)
                GateResidentEntity(
                  letter: firstLetter(person.name),
                  name: person.name,
                  line: person.line ?? match.unitName ?? '',
                ),
            ],
          ),
      if (_matches.any((match) => match.passHolders.isNotEmpty))
        GateSearchSectionEntity(
          title: LocaleKeys.gateSearchRegisteredSection.tr(),
          people: [
            for (final match in _matches)
              for (final person in match.passHolders)
                GateResidentEntity(
                  letter: firstLetter(person.name),
                  name: person.name,
                  line: person.line ?? match.unitName ?? '',
                ),
          ],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      backRow: AppBackRow(title: LocaleKeys.gateSearchTitle.tr()),
      body: GateSearchBody(
        filters: [
          LocaleKeys.gateSearchFilterResidents.tr(),
          LocaleKeys.gateSearchFilterVisitors.tr(),
          LocaleKeys.gateSearchFilterCars.tr(),
        ],
        sections: _sections,
        onQueryChanged: _onQueryChanged,
        emptyState: _isSearching
            ? const AppStatusBody.loading()
            : AppStatusBody.message(
                icon: AppIcons.search,
                title: _message,
                line: '',
              ),
      ),
    );
  }
}
