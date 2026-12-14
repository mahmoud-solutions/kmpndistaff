import 'package:equatable/equatable.dart';

import 'tech_cleaning_item_entity.dart';

/// The states of a work order (`ops.work_order_status`).
enum WorkOrderStatus {
  newOrder,
  reopened,
  onTheWay,
  inProgress,
  waitingForPart,
  done,
  notSolved,
  cancelled;

  static WorkOrderStatus fromCode(String? value) => switch (value) {
        'reopened' => reopened,
        'on_the_way' => onTheWay,
        'in_progress' => inProgress,
        'waiting_for_part' => waitingForPart,
        'done' || 'closed' => done,
        'not_solved' => notSolved,
        'cancelled' || 'canceled' => cancelled,
        _ => newOrder,
      };

  bool get canStartGoing => this == newOrder || this == reopened;
  bool get isWorking => this == inProgress || this == waitingForPart;
  bool get isFinished => this == done || this == notSolved || this == cancelled;
}

/// A technician's work order: a row of `my_tasks`, completed with
/// `task_detail` when the order is opened.
class TechWorkOrderEntity extends Equatable {
  const TechWorkOrderEntity({
    required this.id,
    required this.status,
    required this.version,
    this.kind,
    this.trade,
    this.unitName,
    this.place,
    this.title,
    this.description,
    this.isUrgent = false,
    this.preferredWindow,
    this.dueAt,
    this.isCurrent = false,
    this.residentName,
    this.residentPhone,
    this.allowsEntryWhenAway,
    this.reference,
    this.cleaningItems = const [],
    this.photoPaths = const [],
    this.parcelId,
    this.parcelStatus,
  });

  final String id;
  final WorkOrderStatus status;

  /// Sent back with every step (optimistic locking).
  final int version;

  /// request, fault, planned, recurring, delivery…
  final String? kind;

  /// plumbing, electricity, ac, carpentry, cleaning, delivery, other.
  final String? trade;
  final String? unitName;
  final String? place;
  final String? title;
  final String? description;
  final bool isUrgent;
  final String? preferredWindow;
  final DateTime? dueAt;
  final bool isCurrent;
  final String? residentName;
  final String? residentPhone;

  /// Whether the resident lets the technician in with the security key
  /// when nobody is home (`allow_entry_when_away` of `task_detail`).
  final bool? allowsEntryWhenAway;
  final String? reference;
  final List<TechCleaningItemEntity> cleaningItems;
  final List<String> photoPaths;
  final String? parcelId;
  final String? parcelStatus;

  TechWorkOrderEntity withDetail({
    String? residentName,
    String? residentPhone,
    bool? allowsEntryWhenAway,
    String? reference,
    String? description,
    String? place,
    List<TechCleaningItemEntity>? cleaningItems,
    List<String>? photoPaths,
    String? parcelId,
    String? parcelStatus,
  }) =>
      TechWorkOrderEntity(
        id: id,
        status: status,
        version: version,
        kind: kind,
        trade: trade,
        unitName: unitName,
        place: place ?? this.place,
        title: title,
        description: description ?? this.description,
        isUrgent: isUrgent,
        preferredWindow: preferredWindow,
        dueAt: dueAt,
        isCurrent: isCurrent,
        residentName: residentName ?? this.residentName,
        residentPhone: residentPhone ?? this.residentPhone,
        allowsEntryWhenAway: allowsEntryWhenAway ?? this.allowsEntryWhenAway,
        reference: reference ?? this.reference,
        cleaningItems: cleaningItems ?? this.cleaningItems,
        photoPaths: photoPaths ?? this.photoPaths,
        parcelId: parcelId ?? this.parcelId,
        parcelStatus: parcelStatus ?? this.parcelStatus,
      );

  @override
  List<Object?> get props => [id, status, version, residentName];
}
