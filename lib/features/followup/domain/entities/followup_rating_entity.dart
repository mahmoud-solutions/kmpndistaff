import 'package:flutter/widgets.dart';

class FollowupRatingEntity {
  const FollowupRatingEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.technicianName,
    required this.score,
  });

  final String id;
  final IconData icon;
  final String title;
  final String technicianName;
  final int score;
}
