/// The incident types `report_incident` accepts (`p_type_code`).
enum GateIncidentType {
  parking('parking'),
  suspiciousPerson('suspicious_person'),
  damage('damage'),
  noise('noise'),
  fireRisk('fire_risk'),
  otherProblem('other_problem'),
  vehicleReport('vehicle_report');

  const GateIncidentType(this.code);

  final String code;
}
