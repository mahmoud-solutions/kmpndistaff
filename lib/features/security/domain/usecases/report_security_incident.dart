import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/security_backend_entities.dart';
import '../repositories/security_repository.dart';

class ReportSecurityIncidentParams extends Equatable {
  const ReportSecurityIncidentParams({
    required this.compoundId,
    required this.typeCode,
    required this.place,
    this.description,
    this.photos = const [],
    this.notifyManagement = false,
    this.latitude,
    this.longitude,
  });

  final int compoundId;
  final String typeCode;
  final String place;
  final String? description;
  final List<Uint8List> photos;
  final bool notifyManagement;
  final double? latitude;
  final double? longitude;

  @override
  List<Object?> get props => [
        compoundId,
        typeCode,
        place,
        description,
        photos.length,
        notifyManagement,
        latitude,
        longitude,
      ];
}

/// report_incident from the security supervisor.
class ReportSecurityIncident extends UseCase<SecurityReportedIncidentEntity,
    ReportSecurityIncidentParams> {
  const ReportSecurityIncident(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecurityReportedIncidentEntity> call(
          ReportSecurityIncidentParams params) =>
      _repository.reportIncident(
          compoundId: params.compoundId,
          typeCode: params.typeCode,
          place: params.place,
          description: params.description,
          photos: params.photos.take(3).toList(),
          notifyManagement: params.notifyManagement,
          latitude: params.latitude,
          longitude: params.longitude);
}
