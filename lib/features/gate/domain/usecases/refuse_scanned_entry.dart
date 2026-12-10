import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/gate_repository.dart';

class RefuseScannedEntryParams extends Equatable {
  const RefuseScannedEntryParams({
    required this.scanId,
    required this.reasonCode,
    this.note,
  });

  final String scanId;
  final String reasonCode;
  final String? note;

  @override
  List<Object?> get props => [scanId, reasonCode, note];
}

/// refuse_entry with id_mismatch, resident_asked_block, other or the scan's reason.
class RefuseScannedEntry extends UseCase<void, RefuseScannedEntryParams> {
  const RefuseScannedEntry(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(RefuseScannedEntryParams params) =>
      _repository.refuseScannedEntry(
          scanId: params.scanId,
          reasonCode: params.reasonCode,
          note: params.note);
}
