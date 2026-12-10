import 'gate_notification_entity.dart';

class GateNotificationSectionEntity {
  const GateNotificationSectionEntity(
      {required this.title, required this.items, this.linkLabel});

  final String title;
  final List<GateNotificationEntity> items;
  final String? linkLabel;
}
