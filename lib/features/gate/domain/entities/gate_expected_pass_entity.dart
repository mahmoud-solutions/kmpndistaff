import 'package:equatable/equatable.dart';

/// A row of `expected_arrivals`: a pass whose window starts or is open soon.
class GateExpectedPassEntity extends Equatable {
  const GateExpectedPassEntity({
    required this.passId,
    required this.kind,
    this.code,
    this.unitName,
    this.visitorName,
    this.provider,
    this.noteToGuard,
    this.plateLetters,
    this.plateDigits,
    this.vehicleModel,
    this.windowStartsAt,
    this.windowEndsAt,
    this.expectedAt,
    this.isTruck = false,
  });

  final String passId;

  /// guest, worker, delivery, visitor_vehicle, ride…
  final String kind;
  final String? code;
  final String? unitName;
  final String? visitorName;
  final String? provider;
  final String? noteToGuard;
  final String? plateLetters;
  final String? plateDigits;
  final String? vehicleModel;
  final DateTime? windowStartsAt;
  final DateTime? windowEndsAt;
  final DateTime? expectedAt;
  final bool isTruck;

  @override
  List<Object?> get props => [passId, kind, code, expectedAt, isTruck];
}
