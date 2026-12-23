class FinanceRegistrationRowEntity {
  const FinanceRegistrationRowEntity({
    required this.registrationId,
    required this.relationship,
    required this.openDuesPiastres,
    this.profileName,
    this.unitName,
    this.submittedAt,
  });

  final String registrationId;
  final String relationship;
  final int openDuesPiastres;
  final String? profileName;
  final String? unitName;
  final DateTime? submittedAt;
}
