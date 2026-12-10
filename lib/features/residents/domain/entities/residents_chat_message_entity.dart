class ResidentsChatMessageEntity {
  const ResidentsChatMessageEntity(
      {required this.text, required this.time, required this.isFromStaff});

  final String text;
  final String time;
  final bool isFromStaff;
}
