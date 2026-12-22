class ResidentDocumentEntity {
  const ResidentDocumentEntity({
    required this.id,
    required this.kind,
    required this.hasFile,
    this.titleArabic,
    this.titleEnglish,
    this.unitName,
    this.docDate,
    this.expiryDate,
    this.reviewStatus,
    this.storagePath,
  });

  final int id;
  final String kind;
  final bool hasFile;
  final String? titleArabic;
  final String? titleEnglish;
  final String? unitName;
  final DateTime? docDate;
  final DateTime? expiryDate;
  final String? reviewStatus;
  final String? storagePath;
}
