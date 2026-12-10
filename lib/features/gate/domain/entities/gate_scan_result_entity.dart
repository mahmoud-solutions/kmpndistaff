import 'gate_fact_entity.dart';
import 'gate_scan_status.dart';

class GateScanResultEntity {
  const GateScanResultEntity({
    required this.status,
    required this.reason,
    required this.facts,
    this.personLetter,
    this.personName,
    this.personLine,
    this.residentName,
  });

  final GateScanStatus status;
  final String reason;
  final List<GateFactEntity> facts;
  final String? personLetter;
  final String? personName;
  final String? personLine;
  final String? residentName;

  bool get isAllowed => status.isAllowed;
}
