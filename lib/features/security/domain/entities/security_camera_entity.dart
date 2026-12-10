class SecurityCameraEntity {
  const SecurityCameraEntity(
      {required this.id,
      required this.name,
      required this.state,
      required this.isLive});

  final String id;
  final String name;
  final String state;
  final bool isLive;
}
