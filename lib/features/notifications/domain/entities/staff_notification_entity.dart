import 'package:equatable/equatable.dart';

/// A row of `my_notifications`.
class StaffNotificationEntity extends Equatable {
  const StaffNotificationEntity({
    required this.id,
    required this.type,
    required this.createdAt,
    this.category,
    this.title,
    this.body,
    this.readAt,
  });

  final String id;

  /// For example gate.walkin.approved or parcel_received.
  final String type;
  final String? category;
  final DateTime createdAt;

  /// Taken from the notification's params when the server sends them.
  final String? title;
  final String? body;
  final DateTime? readAt;

  bool get isUnread => readAt == null;

  @override
  List<Object?> get props => [id, readAt];
}
