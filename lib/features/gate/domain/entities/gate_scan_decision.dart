/// What the server decided for a scanned QR, a typed code or a plate.
enum GateScanDecision {
  /// A resident: the entry was logged already, nothing to tap.
  residentLogged('resident_logged'),

  /// A valid pass: the guard taps «السماح بالدخول» or refuses with a reason.
  valid('valid'),

  /// The guard must decide (for example a pass that needs an ID check).
  needsDecision('needs_decision'),

  /// Not allowed: the guard logs the refusal.
  refused('refused');

  const GateScanDecision(this.code);

  final String code;

  bool get canBeAdmitted => this == valid || this == needsDecision;

  static GateScanDecision fromCode(String? value) => switch (value) {
        'resident_logged' || 'resident' => residentLogged,
        'valid' || 'allowed' || 'ok' => valid,
        'needs_decision' => needsDecision,
        _ => refused,
      };
}
