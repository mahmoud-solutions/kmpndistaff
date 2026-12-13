import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/admin_backend_entities.dart';

class AdminAuditState extends Equatable {
  const AdminAuditState({
    this.sectionIndex = 0,
    this.extraEntries = const {},
    this.finishedSections = const {},
  });

  final int sectionIndex;
  final Map<int, List<AdminAuditEntryEntity>> extraEntries;
  final Set<int> finishedSections;

  List<AdminAuditEntryEntity> extraOf(int index) =>
      extraEntries[index] ?? const [];

  @override
  List<Object?> get props => [sectionIndex, extraEntries, finishedSections];
}

class AdminAuditCubit extends Cubit<AdminAuditState> {
  AdminAuditCubit() : super(const AdminAuditState());

  void selectSection(int index) => emit(AdminAuditState(
        sectionIndex: index,
        extraEntries: state.extraEntries,
        finishedSections: state.finishedSections,
      ));

  void addPage(int index, List<AdminAuditEntryEntity> page, int pageSize) =>
      emit(AdminAuditState(
        sectionIndex: state.sectionIndex,
        extraEntries: {
          ...state.extraEntries,
          index: [...state.extraOf(index), ...page],
        },
        finishedSections: page.length < pageSize
            ? {...state.finishedSections, index}
            : state.finishedSections,
      ));
}
