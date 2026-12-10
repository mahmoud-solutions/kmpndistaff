import 'gate_arrival_kind.dart';
import 'gate_fact_entity.dart';

class GateArrivalEntity {
  const GateArrivalEntity({
    required this.kind,
    required this.heroLine,
    required this.facts,
    required this.explanation,
    required this.residentName,
  });

  final GateArrivalKind kind;
  final String heroLine;
  final List<GateFactEntity> facts;
  final String explanation;
  final String residentName;
}
