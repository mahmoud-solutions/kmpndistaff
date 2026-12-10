import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/facilities_booking_entity.dart';
import '../../domain/entities/facilities_facility_entity.dart';
import '../../domain/entities/facility_backend_entities.dart';
import '../../domain/usecases/get_facilities_status.dart';

/// Shared reads and texts of the facilities screens with a backend.
abstract final class FacilitiesBackend {
  static ResultFuture<List<FacilityStatusEntity>> loadFacilities() =>
      StaffCompound.run(
          (compoundId) => serviceLocator<GetFacilitiesStatus>()(compoundId));

  /// The facility with that id, or null.
  static ResultFuture<FacilityStatusEntity?> loadFacility(int? id) async {
    final result = await loadFacilities();
    return result.map((facilities) {
      for (final facility in facilities) {
        if (facility.facilityId == id) return facility;
      }
      return null;
    });
  }

  /// An icon guessed from the facility's English title.
  static IconData iconOf(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('pool') || lower.contains('swim')) return AppIcons.waves;
    if (lower.contains('gym') || lower.contains('fitness')) {
      return AppIcons.dumbbell;
    }
    if (lower.contains('padel') ||
        lower.contains('tennis') ||
        lower.contains('court') ||
        lower.contains('football')) {
      return AppIcons.trophy;
    }
    return AppIcons.building;
  }

  static String peopleLine(FacilityStatusEntity facility) {
    if (facility.isClosed) {
      final until = facility.closedUntil;
      return until == null
          ? facility.label ?? ''
          : LocaleKeys.facilitiesBackendClosedUntil
              .tr(namedArgs: {'time': formatClock(clockOf(until))});
    }
    return facility.label ??
        LocaleKeys.facilitiesBackendPeopleOf.tr(namedArgs: {
          'count': ltrIsolate('${facility.peopleInside}'),
          'max': ltrIsolate('${facility.maxOccupancy}'),
        });
  }

  static FacilitiesFacilityEntity row(
    FacilityStatusEntity facility,
    String languageCode,
  ) =>
      FacilitiesFacilityEntity(
        id: '${facility.facilityId}',
        icon: iconOf(facility.titleEnglish),
        name: facility.titleFor(languageCode),
        line: peopleLine(facility),
        isOpen: !facility.isClosed,
      );

  static FacilitiesBookingEntity bookingRow(
    FacilityBookingEntity booking,
    String languageCode,
  ) =>
      FacilitiesBookingEntity(
        id: booking.bookingId,
        icon: iconOf(booking.facilityTitleEnglish ?? ''),
        facility: booking.facilityTitleFor(languageCode),
        residentName: booking.bookerName ?? '',
        unit: booking.unitName ?? '',
        time: booking.startsAt == null
            ? ''
            : formatClock(clockOf(booking.startsAt!)),
      );
}
