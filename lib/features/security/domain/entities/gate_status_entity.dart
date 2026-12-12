import 'package:equatable/equatable.dart';

/// One gate of `gates_status`.
class GateStatusEntity extends Equatable {
  const GateStatusEntity({
    required this.name,
    this.entriesLastHour = 0,
    this.lastBundleAt,
    this.officerName,
    this.officerPhone,
  });

  final String name;
  final int entriesLastHour;

  /// When the gate's scanner last downloaded its offline bundle.
  final DateTime? lastBundleAt;
  final String? officerName;
  final String? officerPhone;

  @override
  List<Object?> get props =>
      [name, entriesLastHour, lastBundleAt, officerName, officerPhone];
}
