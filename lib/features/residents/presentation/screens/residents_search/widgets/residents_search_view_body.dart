import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_status_body.dart';
import '../../../../domain/entities/residents_person_entity.dart';
import '../../../../helpers/residents_helpers.dart';
import '../../../manger/cubits/residents_search_cubit/residents_search_cubit.dart';
import '../../../manger/cubits/residents_search_cubit/residents_search_state.dart';
import '../../../residents_routes.dart';
import '../../../widgets/residents_list/residents_list_body.dart';

class ResidentsSearchViewBody extends StatelessWidget {
  const ResidentsSearchViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ResidentsSearchCubit>();
    final languageCode = context.locale.languageCode;
    return BlocBuilder<ResidentsSearchCubit, ResidentsSearchState>(
      builder: (context, state) {
        final shownRows = getResidentsOfFilter(state.rows, state.filterIndex);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ResidentsListBody(
              filters: [
                LocaleKeys.commonAll.tr(),
                LocaleKeys.residentsListOwners.tr(),
                LocaleKeys.residentsListTenants.tr(),
                LocaleKeys.residentsListCompanies.tr(),
              ],
              searchController: cubit.searchController,
              onSearchChanged: (_) => cubit.getResidents(),
              initialFilterIndex: state.filterIndex,
              onFilterSelected: cubit.selectFilter,
              residents: [
                for (final row in shownRows)
                  ResidentsPersonEntity(
                    id: '${row.profileId}',
                    letter: '',
                    name: row.displayName(languageCode),
                    line: [row.unitName, row.role]
                        .whereType<String>()
                        .where((part) => part.isNotEmpty)
                        .join('، '),
                  ),
              ],
              onResidentPressed: (person) =>
                  context.push(ResidentsRoutes.resident(person.id)),
            ),
            switch (state) {
              ResidentsSearchInitialState() || ResidentsSearchLoadingState() =>
                const AppStatusBody.loading(),
              ResidentsSearchFailureState(:final message) =>
                AppStatusBody.message(
                  icon: AppIcons.wifiOff,
                  title: LocaleKeys.residentsBackendNoResidents.tr(),
                  line: message,
                ),
              ResidentsSearchNeedsMoreLettersState() => AppStatusBody.message(
                  icon: AppIcons.search,
                  title: LocaleKeys.residentsBackendSearchMoreLetters.tr(),
                  line: '',
                ),
              _ when shownRows.isEmpty => AppStatusBody.message(
                  icon: AppIcons.users,
                  title: LocaleKeys.residentsBackendNoResidents.tr(),
                  line: '',
                ),
              _ => const SizedBox.shrink(),
            },
          ],
        );
      },
    );
  }
}
