import 'gate_scan_status.dart';

class GateDemoPassEntity {
  const GateDemoPassEntity(
      {required this.letter,
      required this.name,
      required this.line,
      required this.status});

  final String letter;
  final String name;
  final String line;
  final GateScanStatus status;
}
