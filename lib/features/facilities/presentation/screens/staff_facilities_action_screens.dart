import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_list_row_card.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/facilities_affected_booking_entity.dart';
import '../../domain/entities/facilities_scan_status.dart';
import '../../domain/entities/facility_backend_entities.dart';
import '../../domain/usecases/check_in_facility_booking.dart';
import '../../domain/usecases/close_facility.dart';
import '../../domain/usecases/count_facility_in.dart';
import '../../domain/usecases/count_facility_out.dart';
import '../../domain/usecases/preview_facility_closure.dart';
import '../../domain/usecases/search_facility_bookings.dart';
import '../backend/facilities_backend.dart';
import '../facilities_routes.dart';
import '../widgets/facilities_close/facilities_close_body.dart';
import '../widgets/facilities_counter/facilities_counter_body.dart';
import '../widgets/facilities_scan_result/facilities_scan_result_body.dart';

/// The live counter with a backend: `occupancy_in` / `occupancy_out`. The
/// server refuses at the maximum (`at_capacity`).
class StaffFacilitiesCounterScreen extends StatefulWidget {
  const StaffFacilitiesCounterScreen({super.key, required this.facilityId});

  final String facilityId;

  @override
  State<StaffFacilitiesCounterScreen> createState() =>
      _StaffFacilitiesCounterScreenState();
}

class _StaffFacilitiesCounterScreenState
    extends State<StaffFacilitiesCounterScreen> {
  int? _count;
  DateTime? _lastEntry;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final id = int.tryParse(widget.facilityId);
    return AppLoadView<FacilityStatusEntity?>(
      load: () => FacilitiesBackend.loadFacility(id),
      surface: AppSurface.dark,
      backRow: AppBackRow(title: LocaleKeys.facilitiesResultFacility.tr()),
      builder: (context, facility, reload) {
        final count = _count ?? facility?.peopleInside ?? 0;
        final capacity = facility?.maxOccupancy ?? 0;
        final lastEntry = _lastEntry;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            surface: AppSurface.dark,
            backRow: AppBackRow(
                title: facility?.titleFor(languageCode) ??
                    LocaleKeys.facilitiesResultFacility.tr()),
            body: FacilitiesCounterBody(
              count: count,
              capacity: capacity,
              lastEntry: lastEntry == null
                  ? ''
                  : LocaleKeys.facilitiesCounterLastEntry
                      .tr(namedArgs: {'time': formatClock(clockOf(lastEntry))}),
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.facilitiesCounterHint
                  .tr(namedArgs: {'count': '$capacity'}),
              secondary: AppSecondaryButton(
                label: LocaleKeys.facilitiesCounterCheckOut.tr(),
                icon: AppIcons.minus,
                onPressed: id == null || count <= 0
                    ? null
                    : () => send(
                          () => serviceLocator<CountFacilityOut>()(id),
                          onSuccess: (int newCount) =>
                              setState(() => _count = newCount),
                        ),
              ),
              primary: AppPrimaryButton(
                label: LocaleKeys.facilitiesCounterCheckIn.tr(),
                icon: AppIcons.plus,
                onPressed: id == null || (capacity > 0 && count >= capacity)
                    ? null
                    : () => send(
                          () => serviceLocator<CountFacilityIn>()(id),
                          onSuccess: (int newCount) => setState(() {
                            _count = newCount;
                            _lastEntry = DateTime.now();
                          }),
                        ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Check-in of a booking with a backend. Reached from the bookings list or
/// the name search; «تسجيل الحضور» calls `check_in_booking`, which answers
/// wrong_time outside the slot.
class StaffFacilitiesBookingResultScreen extends StatefulWidget {
  const StaffFacilitiesBookingResultScreen({super.key, required this.booking});

  final FacilityBookingEntity booking;

  @override
  State<StaffFacilitiesBookingResultScreen> createState() =>
      _StaffFacilitiesBookingResultScreenState();
}

class _StaffFacilitiesBookingResultScreenState
    extends State<StaffFacilitiesBookingResultScreen> {
  FacilityCheckInEntity? _wrongTime;

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final languageCode = context.locale.languageCode;
    final name = booking.bookerName ?? '';
    final wrongTime = _wrongTime;
    final startsAt = wrongTime?.correctStartsAt ?? booking.startsAt;
    final endsAt = wrongTime?.correctEndsAt ?? booking.endsAt;
    final range = startsAt == null || endsAt == null
        ? ''
        : formatTimeRange(clockOf(startsAt), clockOf(endsAt));
    final isValid = wrongTime == null;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.facilitiesResultTitle.tr()),
        body: FacilitiesScanResultBody(
          isValid: isValid,
          title: isValid
              ? LocaleKeys.facilitiesResultValid.tr()
              : LocaleKeys.facilitiesResultWrongTime.tr(),
          line: isValid
              ? booking.facilityTitleFor(languageCode)
              : LocaleKeys.facilitiesResultWrongTimeLine.tr(namedArgs: {
                  'name': name,
                  'time':
                      startsAt == null ? '' : formatClock(clockOf(startsAt)),
                }),
          facts: [
            AppInfoLineData(
              icon: AppIcons.user,
              label: LocaleKeys.facilitiesResultResident.tr(),
              value: LocaleKeys.facilitiesBookingsLine.tr(namedArgs: {
                'resident': name,
                'unit': booking.unitName ?? '',
              }),
            ),
            AppInfoLineData(
              icon: AppIcons.clock,
              label: LocaleKeys.facilitiesResultTime.tr(),
              value: range,
            ),
            AppInfoLineData(
              icon: AppIcons.users,
              label: LocaleKeys.facilitiesResultGuests.tr(),
              value: LocaleKeys.facilitiesBackendGuests.tr(
                  namedArgs: {'count': ltrIsolate('${booking.guestCount}')}),
            ),
            AppInfoLineData(
              icon: AppIcons.creditCard,
              label: LocaleKeys.facilitiesResultPayment.tr(),
              value: booking.feePiastres == 0
                  ? LocaleKeys.facilitiesBackendFree.tr()
                  : LocaleKeys.facilitiesBackendFee.tr(namedArgs: {
                      'amount': formatThousands(booking.feePiastres / 100),
                    }),
            ),
          ],
          note: isValid ? null : LocaleKeys.facilitiesResultBookingOnly.tr(),
        ),
        pinned: isValid
            ? AppPinnedActions(
                explanation: LocaleKeys.facilitiesResultValidHint
                    .tr(namedArgs: {'name': name}),
                primary: AppPrimaryButton(
                  label: LocaleKeys.facilitiesTodayCheckIn.tr(),
                  icon: AppIcons.logIn,
                  isLoading: isBusy,
                  onPressed: () => send(
                    () => serviceLocator<CheckInFacilityBooking>()(
                        booking.bookingId),
                    onSuccess: (FacilityCheckInEntity result) {
                      if (!result.isCheckedIn) {
                        setState(() => _wrongTime = result);
                        return;
                      }
                      context.showAppMessage(
                          LocaleKeys.facilitiesBackendCheckedIn.tr());
                      context.go(FacilitiesRoutes.today);
                    },
                  ),
                ),
              )
            : AppPinnedActions(
                primary: AppPrimaryButton(
                  label: LocaleKeys.facilitiesResultScanAnother.tr(),
                  icon: AppIcons.scanLine,
                  onPressed: () => context.pop(),
                ),
              ),
      ),
    );
  }
}

/// «تسجيل حضور» with a backend: reading the booking QR needs a camera
/// package, so the officer searches the booking by name or unit
/// (`search_bookings`) and opens its check-in.
class StaffFacilitiesScannerScreen extends StatefulWidget {
  const StaffFacilitiesScannerScreen({super.key});

  @override
  State<StaffFacilitiesScannerScreen> createState() =>
      _StaffFacilitiesScannerScreenState();
}

class _StaffFacilitiesScannerScreenState
    extends State<StaffFacilitiesScannerScreen> {
  Timer? _debounce;
  List<FacilityBookingEntity> _bookings = const [];
  String _message = LocaleKeys.facilitiesBackendSearchHint.tr();

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      if (query.trim().length < 2) {
        setState(() {
          _bookings = const [];
          _message = LocaleKeys.facilitiesBackendSearchHint.tr();
        });
        return;
      }
      final result = await StaffCompound.run(
        (compoundId) => serviceLocator<SearchFacilityBookings>()(
          SearchFacilityBookingsParams(compoundId: compoundId, query: query),
        ),
      );
      if (!mounted) return;
      setState(() => result.match(
            (failure) {
              _bookings = const [];
              _message = failure.toLocalizedMessage();
            },
            (bookings) {
              _bookings = bookings;
              _message = LocaleKeys.commonNoResults.tr();
            },
          ));
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.facilitiesScannerTitle.tr()),
      body: Padding(
        padding: AppSpace.screenHorizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              icon: AppIcons.search,
              label: LocaleKeys.facilitiesScannerSearchByName.tr(),
              hint: LocaleKeys.facilitiesBackendSearchHint.tr(),
              autofocus: true,
              onChanged: _onQueryChanged,
            ),
            Gap.h16,
            if (_bookings.isEmpty)
              AppStatusBody.message(
                icon: AppIcons.calendarCheck,
                title: _message,
                line: '',
              )
            else
              for (final booking in _bookings) ...[
                AppListRowCard(
                  icon: FacilitiesBackend.iconOf(
                      booking.facilityTitleEnglish ?? ''),
                  title: booking.facilityTitleFor(languageCode),
                  subtitle: LocaleKeys.facilitiesBookingsLine.tr(namedArgs: {
                    'resident': booking.bookerName ?? '',
                    'unit': booking.unitName ?? '',
                  }),
                  onTap: () => context.push(
                    FacilitiesRoutes.result(FacilitiesScanStatus.valid),
                    extra: booking,
                  ),
                ),
                Gap.h8,
              ],
          ],
        ),
      ),
    );
  }
}

/// «إغلاق مرفق» with a backend: closes from the next full hour for four
/// hours; the affected bookings come from `close_facility_preview`, and the
/// confirmed closure (`close_facility`) cancels and refunds them.
class StaffFacilitiesCloseScreen extends StatefulWidget {
  const StaffFacilitiesCloseScreen({super.key, required this.facilityId});

  final String facilityId;

  @override
  State<StaffFacilitiesCloseScreen> createState() =>
      _StaffFacilitiesCloseScreenState();
}

class _StaffFacilitiesCloseScreenState
    extends State<StaffFacilitiesCloseScreen> {
  static const List<String> _reasonCodes = [
    'maintenance',
    'private_event',
    'other',
  ];

  late final DateTime _from = () {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, now.hour + 1);
  }();
  late final DateTime _until = _from.add(const Duration(hours: 4));
  int _reasonIndex = 0;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final id = int.tryParse(widget.facilityId) ?? 0;
    final backRow = AppBackRow(title: LocaleKeys.facilitiesCloseTitle.tr());
    return AppLoadView<(FacilityStatusEntity?, List<FacilityBookingEntity>)>(
      load: () async {
        final facility = await FacilitiesBackend.loadFacility(id);
        final affected = await serviceLocator<PreviewFacilityClosure>()(
          PreviewFacilityClosureParams(
              facilityId: id, from: _from, until: _until),
        );
        return facility.flatMap(
            (facility) => affected.map((bookings) => (facility, bookings)));
      },
      backRow: backRow,
      builder: (context, data, reload) {
        final (facility, affected) = data;
        final facilityName = facility?.titleFor(languageCode) ?? '';
        final range = formatTimeRange(clockOf(_from), clockOf(_until));
        final fromDay = dayAndDateOf(_from, languageCode);
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: FacilitiesCloseBody(
              facilityName: facilityName,
              reasons: [
                LocaleKeys.facilitiesCloseMaintenance.tr(),
                LocaleKeys.facilitiesClosePrivateEvent.tr(),
                LocaleKeys.facilitiesCloseOther.tr(),
              ],
              onReasonChanged: (index) => _reasonIndex = index,
              fromTime: LocaleKeys.facilitiesBackendAt.tr(namedArgs: {
                'day': fromDay,
                'time': formatClock(clockOf(_from)),
              }),
              toTime: LocaleKeys.facilitiesBackendAt.tr(namedArgs: {
                'day': dayAndDateOf(_until, languageCode),
                'time': formatClock(clockOf(_until)),
              }),
              affected: [
                for (final booking in affected)
                  FacilitiesAffectedBookingEntity(
                    letter: firstLetter(booking.bookerName ?? ''),
                    name: booking.bookerName ?? '',
                    unit: booking.unitName ?? '',
                    time: booking.startsAt == null
                        ? ''
                        : formatClock(clockOf(booking.startsAt!)),
                  ),
              ],
            ),
            pinned: AppPinnedActions(
              explanation: affected.isEmpty
                  ? LocaleKeys.facilitiesBackendNoAffected.tr()
                  : LocaleKeys.facilitiesBackendCloseHintCount.tr(
                      namedArgs: {'count': ltrIsolate('${affected.length}')}),
              primary: AppPrimaryButton(
                label: LocaleKeys.facilitiesCloseCloseNamed
                    .tr(namedArgs: {'facility': facilityName}),
                icon: AppIcons.lock,
                isLoading: isBusy,
                onPressed: () async {
                  final isConfirmed = await showAppConfirmSheet(
                    context,
                    icon: AppIcons.lock,
                    title: LocaleKeys.facilitiesCloseCloseNamed
                        .tr(namedArgs: {'facility': '$facilityName $range'}),
                    message: LocaleKeys.facilitiesCloseConfirmLine.tr(),
                    confirmLabel: LocaleKeys.facilitiesCloseConfirm.tr(),
                    confirmIcon: AppIcons.lock,
                    cancelLabel: LocaleKeys.commonBack.tr(),
                  );
                  if (!isConfirmed || !context.mounted) return;
                  await send(
                    () => serviceLocator<CloseFacility>()(CloseFacilityParams(
                      facilityId: id,
                      reasonCode: _reasonCodes[_reasonIndex],
                      from: _from,
                      until: _until,
                    )),
                    onSuccess: (_) {
                      context.showAppMessage(
                          LocaleKeys.facilitiesBackendClosedDone.tr());
                      context.go(FacilitiesRoutes.list);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
