import 'package:equatable/equatable.dart';

/// The filters of `gate_log` (null = everything).
enum GateLogFilter {
  entries('entries'),
  refusals('refusals'),
  manual('manual');

  const GateLogFilter(this.code);

  final String code;
}

/// A row of `gate_log`.
class GateLogEventEntity extends Equatable {
  const GateLogEventEntity({
    required this.eventId,
    required this.occurredAt,
    required this.kind,
    this.method,
    this.label,
    this.unitId,
    this.unitName,
    this.reasonCode,
    this.officerName,
    this.isOffline = false,
    this.note,
  });

  final String eventId;
  final DateTime occurredAt;

  /// entry, refusal, exit…
  final String kind;

  /// qr, code, plate, walkin, emergency_vehicle…
  final String? method;
  final String? label;
  final int? unitId;
  final String? unitName;
  final String? reasonCode;
  final String? officerName;
  final bool isOffline;
  final String? note;

  bool get isRefusal => kind.contains('refus');
  bool get isManual =>
      method == 'code' || method == 'manual' || method == 'walkin';

  @override
  List<Object?> get props => [eventId, occurredAt, kind, method, label];
}
