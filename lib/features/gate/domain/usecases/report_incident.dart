import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_incident_type.dart';
import '../repositories/gate_repository.dart';

class ReportIncidentParams extends Equatable {
  const ReportIncidentParams({
    required this.compoundId,
    required this.type,
    required this.place,
    this.description,
    this.gateId,
    this.photos = const [],
  });

  final int compoundId;
  final GateIncidentType type;
  final String place;
  final String? description;
  final int? gateId;

  /// Up to three JPEG photos of the problem.
  final List<Uint8List> photos;

  @override
  List<Object?> get props =>
      [compoundId, type, place, description, gateId, photos.length];
}

/// report_incident: the report reaches the security supervisor. Returns the
/// incident id.
class ReportIncident extends UseCase<int, ReportIncidentParams> {
  const ReportIncident(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<int> call(ReportIncidentParams params) {
    final description = params.description?.trim();
    return _repository.reportIncident(
      compoundId: params.compoundId,
      type: params.type,
      place: params.place.trim(),
      description:
          description == null || description.isEmpty ? null : description,
      gateId: params.gateId,
      photos: params.photos.take(3).toList(),
    );
  }
}
