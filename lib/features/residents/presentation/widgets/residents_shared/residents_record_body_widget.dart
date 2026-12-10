import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../domain/entities/residents_document_entity.dart';
import 'residents_documents_card_widget.dart';

class ResidentsRecordBodyWidget extends StatelessWidget {
  const ResidentsRecordBodyWidget({
    super.key,
    required this.letter,
    required this.name,
    required this.line,
    required this.facts,
    required this.documents,
    this.header,
    this.onDocumentPressed,
  });

  final String letter;
  final String name;
  final String line;
  final List<AppInfoLineData> facts;
  final List<ResidentsDocumentEntity> documents;
  final Widget? header;
  final ValueChanged<ResidentsDocumentEntity>? onDocumentPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null) ...[header!, Gap.h16],
          AppListRowCard(
              letter: letter, title: name, subtitle: line, showsChevron: false),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
          Gap.h12,
          ResidentsDocumentsCardWidget(
              documents: documents, onDocumentPressed: onDocumentPressed),
        ],
      ),
    );
  }
}
