import 'package:equatable/equatable.dart';

/// A row of `facilities_today` merged with `facilities_status`.
class FacilityStatusEntity extends Equatable {
  const FacilityStatusEntity({
    required this.facilityId,
    required this.titleArabic,
    required this.titleEnglish,
    this.bookingsToday = 0,
    this.checkedInToday = 0,
    this.peopleInside = 0,
    this.maxOccupancy = 0,
    this.isClosed = false,
    this.closedReason,
    this.closedUntil,
    this.label,
    this.nextBookingId,
    this.nextStartsAt,
    this.nextUnitName,
  });

  final int facilityId;
  final String titleArabic;
  final String titleEnglish;
  final int bookingsToday;
  final int checkedInToday;
  final int peopleInside;
  final int maxOccupancy;
  final bool isClosed;
  final String? closedReason;
  final DateTime? closedUntil;

  /// Ready text such as «12 من 40» or «صيانة حتى 20:00».
  final String? label;
  final String? nextBookingId;
  final DateTime? nextStartsAt;
  final String? nextUnitName;

  String titleFor(String languageCode) =>
      languageCode == 'en' && titleEnglish.isNotEmpty
          ? titleEnglish
          : titleArabic;

  @override
  List<Object?> get props =>
      [facilityId, peopleInside, isClosed, bookingsToday, nextBookingId];
}

/// The filters of `bookings_list`.
enum FacilityBookingsFilter {
  today('today'),
  tomorrow('tomorrow'),
  cancelled('cancelled');

  const FacilityBookingsFilter(this.code);

  final String code;
}

/// A row of `bookings_list`, `search_bookings` or `close_facility_preview`.
class FacilityBookingEntity extends Equatable {
  const FacilityBookingEntity({
    required this.bookingId,
    this.facilityId,
    this.facilityTitleArabic,
    this.facilityTitleEnglish,
    this.unitName,
    this.bookerName,
    this.startsAt,
    this.endsAt,
    this.guestCount = 0,
    this.status,
    this.feePiastres = 0,
  });

  final String bookingId;
  final int? facilityId;
  final String? facilityTitleArabic;
  final String? facilityTitleEnglish;
  final String? unitName;
  final String? bookerName;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int guestCount;
  final String? status;

  /// 100 piastres = 1 EGP.
  final int feePiastres;

  String facilityTitleFor(String languageCode) =>
      (languageCode == 'en' ? facilityTitleEnglish : facilityTitleArabic) ??
      facilityTitleArabic ??
      facilityTitleEnglish ??
      '';

  @override
  List<Object?> get props => [bookingId, status, startsAt];
}

/// Answer of `check_in_booking`.
class FacilityCheckInEntity extends Equatable {
  const FacilityCheckInEntity({
    required this.isCheckedIn,
    this.correctStartsAt,
    this.correctEndsAt,
  });

  final bool isCheckedIn;

  /// The booked slot, when it is the wrong time.
  final DateTime? correctStartsAt;
  final DateTime? correctEndsAt;

  @override
  List<Object?> get props => [isCheckedIn, correctStartsAt, correctEndsAt];
}
