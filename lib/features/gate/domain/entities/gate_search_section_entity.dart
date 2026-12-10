import 'gate_resident_entity.dart';

class GateSearchSectionEntity {
  const GateSearchSectionEntity({required this.title, required this.people});

  final String title;
  final List<GateResidentEntity> people;
}
