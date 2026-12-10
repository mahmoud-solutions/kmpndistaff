import '../../domain/entities/gate_resident_match_entity.dart';
import '../../domain/entities/gate_walkin_entities.dart';

/// What the walk-in screens pass along: the request on the server and the
/// names typed on the walk-in screen.
class GateWalkinSession {
  const GateWalkinSession({
    required this.request,
    required this.visitorName,
    required this.resident,
    this.note,
  });

  final GateWalkinRequestEntity request;
  final String visitorName;
  final GateResidentMatchEntity resident;
  final String? note;
}
