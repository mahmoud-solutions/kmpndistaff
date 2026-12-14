import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

class ReportFaultParams extends Equatable {
  const ReportFaultParams({
    required this.compoundId,
    required this.trade,
    required this.place,
    required this.description,
    required this.urgent,
    this.photo,
    this.latitude,
    this.longitude,
  });

  final int compoundId;
  final String trade;
  final String place;
  final String description;
  final bool urgent;
  final Uint8List? photo;
  final double? latitude;
  final double? longitude;

  @override
  List<Object?> get props =>
      [compoundId, trade, place, description, urgent, photo, latitude, longitude];
}

/// report_fault seen in a common area.
class ReportFault extends UseCase<void, ReportFaultParams> {
  const ReportFault(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(ReportFaultParams params) => _repository.reportFault(
      compoundId: params.compoundId,
      trade: params.trade,
      place: params.place,
      description: params.description,
      urgent: params.urgent,
      photo: params.photo,
      latitude: params.latitude,
      longitude: params.longitude);
}
