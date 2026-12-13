import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/presentation/selection_cubit.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/facilities_scan_status.dart';
import '../../domain/entities/facility_backend_entities.dart';
import '../../domain/usecases/get_facility_bookings.dart';
import '../backend/facilities_backend.dart';
import '../facilities_routes.dart';
import '../widgets/facilities_bookings/facilities_bookings_body.dart';
import '../widgets/facilities_facility/facilities_facility_body.dart';
import '../widgets/facilities_list/facilities_list_body.dart';
import '../widgets/facilities_today/facilities_today_body.dart';

/// «اليوم» with a backend: today's bookings, people inside the busiest
/// facility and the next booking (`facilities_today`).
class StaffFacilitiesTodayScreen extends StatelessWidget {
  const StaffFacilitiesTodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return AppLoadView<List<FacilityStatusEntity>>(
      load: FacilitiesBackend.loadFacilities,
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(seconds: 30),
      builder: (context, facilities, reload) {
        final totalBookings = facilities.fold<int>(
            0, (sum, facility) => sum + facility.bookingsToday);
        final busiest = facilities.isEmpty
            ? null
            : (facilities.toList()
                  ..sort((a, b) => b.peopleInside.compareTo(a.peopleInside)))
                .first;
        final upcoming = facilities
            .where((facility) => facility.nextStartsAt != null)
            .toList()
          ..sort((a, b) => a.nextStartsAt!.compareTo(b.nextStartsAt!));
        final next = upcoming.isEmpty ? null : upcoming.first;
        final minutes = next == null
            ? 0
            : next.nextStartsAt!.difference(DateTime.now()).inMinutes;
        return AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: FacilitiesTodayBody(
            staffName: StaffCompound.nameOr(
              LocaleKeys.facilitiesTodayRoleTitle.tr(),
              languageCode: context.locale.languageCode,
            ),
            roleLine: LocaleKeys.commonRoleLine.tr(namedArgs: {
              'role': LocaleKeys.facilitiesTodayRoleTitle.tr(),
              'post': LocaleKeys.rolesFacilitiesPost.tr(),
            }),
            todayBookingsCount: totalBookings,
            inPoolCount: busiest?.peopleInside ?? 0,
            startsIn: next == null
                ? ''
                : LocaleKeys.facilitiesBackendInMinutes.tr(namedArgs: {
                    'count': ltrIsolate('${minutes < 0 ? 0 : minutes}')
                  }),
            nextTitle: next == null
                ? LocaleKeys.facilitiesBackendNoneNext.tr()
                : LocaleKeys.facilitiesSampleAtTime.tr(namedArgs: {
                    'place': next.titleFor(languageCode),
                    'time': formatClock(clockOf(next.nextStartsAt!)),
                  }),
            nextLine: next?.nextUnitName ?? '',
            onTodayBookingsPressed: () => context.go(FacilitiesRoutes.bookings),
            onInPoolPressed: busiest == null
                ? null
                : () => context.push(
                    FacilitiesRoutes.facilityCounter('${busiest.facilityId}')),
            onCheckInPressed: () => context.push(FacilitiesRoutes.scanner),
            onScanPressed: () => context.push(FacilitiesRoutes.scanner),
          ),
        );
      },
    );
  }
}

class StaffFacilitiesBookingsScreen extends StatelessWidget {
  const StaffFacilitiesBookingsScreen({super.key});

  static ResultFuture<Map<FacilityBookingsFilter, List<FacilityBookingEntity>>>
      _loadAll() => StaffCompound.run((compoundId) async {
            final results = await Future.wait([
              for (final filter in FacilityBookingsFilter.values)
                serviceLocator<GetFacilityBookings>()(
                  GetFacilityBookingsParams(
                      compoundId: compoundId, filter: filter),
                ),
            ]);
            final lists =
                <FacilityBookingsFilter, List<FacilityBookingEntity>>{};
            for (var i = 0; i < results.length; i++) {
              final failure = results[i].getLeft().toNullable();
              if (failure != null) return Left(failure);
              lists[FacilityBookingsFilter.values[i]] =
                  results[i].getOrElse((_) => const []);
            }
            return Right(lists);
          });

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return AppLoadView<Map<FacilityBookingsFilter, List<FacilityBookingEntity>>>(
      load: _loadAll,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final filter = FacilityBookingsFilter.values[filterIndex];
            final bookings =
                lists[filter] ?? const <FacilityBookingEntity>[];
            String labelOf(String text, FacilityBookingsFilter of) =>
                '$text ${ltrIsolate('${(lists[of] ?? const []).length}')}';
            return AppScaffold(
              hasTabBar: true,
              body: FacilitiesBookingsBody(
                filters: [
                  labelOf(LocaleKeys.commonToday.tr(),
                      FacilityBookingsFilter.today),
                  labelOf(LocaleKeys.facilitiesBookingsTomorrow.tr(),
                      FacilityBookingsFilter.tomorrow),
                  labelOf(LocaleKeys.facilitiesBookingsCancelled.tr(),
                      FacilityBookingsFilter.cancelled),
                ],
                initialFilterIndex: filterIndex,
                onFilterSelected: context.read<SelectionCubit>().select,
                bookings: [
                  for (final booking in bookings)
                    FacilitiesBackend.bookingRow(booking, languageCode),
                ],
                onBookingPressed: filter == FacilityBookingsFilter.cancelled
                    ? null
                    : (row) async {
                        await context.push(
                          FacilitiesRoutes.result(FacilitiesScanStatus.valid),
                          extra: bookings.firstWhere(
                              (booking) => booking.bookingId == row.id),
                        );
                        await reload();
                      },
                emptyState: AppStatusBody.message(
                  icon: AppIcons.calendarCheck,
                  title: LocaleKeys.facilitiesBackendNoBookings.tr(),
                  line: LocaleKeys.facilitiesBackendNoBookingsLine.tr(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// «المرافق» with a backend: every facility, its occupancy or closure.
class StaffFacilitiesListScreen extends StatelessWidget {
  const StaffFacilitiesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return AppLoadView<List<FacilityStatusEntity>>(
      load: FacilitiesBackend.loadFacilities,
      hasTabBar: true,
      builder: (context, facilities, reload) => AppScaffold(
        hasTabBar: true,
        body: FacilitiesListBody(
          facilities: [
            for (final facility in facilities)
              FacilitiesBackend.row(facility, languageCode),
          ],
          onFacilityPressed: (facility) =>
              context.push(FacilitiesRoutes.facility(facility.id)),
        ),
      ),
    );
  }
}

/// One facility with a backend: occupancy, the next booking, and the
/// buttons to count people, check in, or close it.
class StaffFacilitiesFacilityScreen extends StatelessWidget {
  const StaffFacilitiesFacilityScreen({super.key, required this.facilityId});

  final String facilityId;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return AppLoadView<FacilityStatusEntity?>(
      load: () => FacilitiesBackend.loadFacility(int.tryParse(facilityId)),
      backRow: AppBackRow(title: LocaleKeys.facilitiesResultFacility.tr()),
      builder: (context, facility, reload) {
        if (facility == null) {
          return AppScaffold(
            backRow:
                AppBackRow(title: LocaleKeys.facilitiesResultFacility.tr()),
            body: AppStatusBody.message(
              icon: AppIcons.building2,
              title: LocaleKeys.commonNoResults.tr(),
              line: '',
            ),
          );
        }
        final nextAt = facility.nextStartsAt;
        return AppScaffold(
          backRow: AppBackRow(title: facility.titleFor(languageCode)),
          body: FacilitiesFacilityBody(
            isOpen: !facility.isClosed,
            peopleInside: LocaleKeys.facilitiesFacilityPeopleInside
                .tr(namedArgs: {'count': '${facility.peopleInside}'}),
            capacity: LocaleKeys.facilitiesFacilityCapacity
                .tr(namedArgs: {'count': '${facility.maxOccupancy}'}),
            facts: [
              AppInfoLineData(
                icon: AppIcons.calendarClock,
                label: LocaleKeys.facilitiesFacilityNextBooking.tr(),
                value: nextAt == null
                    ? LocaleKeys.facilitiesBackendNoneNext.tr()
                    : [formatClock(clockOf(nextAt)), facility.nextUnitName]
                        .whereType<String>()
                        .join('، '),
              ),
              if (facility.isClosed)
                AppInfoLineData(
                  icon: AppIcons.lock,
                  label: LocaleKeys.facilitiesCloseReason.tr(),
                  value: FacilitiesBackend.peopleLine(facility),
                ),
            ],
            onSummaryPressed: () =>
                context.push(FacilitiesRoutes.facilityCounter(facilityId)),
          ),
          pinned: AppPinnedActions(
            secondary: AppSecondaryButton(
              label: LocaleKeys.facilitiesFacilityClose.tr(),
              icon: AppIcons.lock,
              onPressed: () => context.push(FacilitiesRoutes.close(facilityId)),
            ),
            primary: AppPrimaryButton(
              label: LocaleKeys.facilitiesScannerTitle.tr(),
              icon: AppIcons.scanLine,
              onPressed: () =>
                  context.push(FacilitiesRoutes.facilityScanner(facilityId)),
            ),
          ),
        );
      },
    );
  }
}
