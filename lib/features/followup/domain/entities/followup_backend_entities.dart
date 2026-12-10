import 'package:equatable/equatable.dart';

/// A row of `ratings_list` (or `rating_detail`).
class RatingRowEntity extends Equatable {
  const RatingRowEntity({
    required this.id,
    required this.stars,
    this.workOrderId,
    this.comment,
    this.isLow = false,
    this.reviewState,
    this.technicianName,
    this.trade,
    this.unitName,
    this.createdAt,
  });

  final String id;
  final int stars;
  final String? workOrderId;
  final String? comment;
  final bool isLow;

  /// pending, reopened, closed_without_reopen…
  final String? reviewState;
  final String? technicianName;
  final String? trade;
  final String? unitName;
  final DateTime? createdAt;

  bool get isPending => reviewState == null || reviewState == 'pending';

  @override
  List<Object?> get props => [id, stars, reviewState];
}

/// `followup_home`.
class FollowupHomeEntity extends Equatable {
  const FollowupHomeEntity({
    this.averageStars = 0,
    this.lowCount = 0,
    this.lowToReview,
  });

  final double averageStars;
  final int lowCount;
  final RatingRowEntity? lowToReview;

  @override
  List<Object?> get props => [averageStars, lowCount, lowToReview];
}

/// A row of `ratings_by_technician`.
class TechnicianScoreEntity extends Equatable {
  const TechnicianScoreEntity({
    required this.name,
    required this.averageStars,
    required this.ratingCount,
  });

  final String name;
  final double averageStars;
  final int ratingCount;

  @override
  List<Object?> get props => [name, averageStars, ratingCount];
}
