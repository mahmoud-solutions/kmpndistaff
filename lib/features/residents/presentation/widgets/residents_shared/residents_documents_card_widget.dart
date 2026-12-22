import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_document_row.dart';
import '../../../domain/entities/residents_document_entity.dart';

class ResidentsDocumentsCardWidget extends StatelessWidget {
  const ResidentsDocumentsCardWidget(
      {super.key, required this.documents, this.label, this.onDocumentPressed});

  final List<ResidentsDocumentEntity> documents;
  final String? label;
  final ValueChanged<ResidentsDocumentEntity>? onDocumentPressed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label ?? LocaleKeys.residentsRecordDocuments.tr(),
            style: AppTextStyles.label.tint(context.palette.textSecondary),
          ),
          if (documents.isEmpty) ...[ //
            Gap.h8, //
            Text( //
              LocaleKeys.residentsBackendNoDocuments.tr(), //
              style: AppTextStyles.secondary.tint(context.palette.textSecondary), //
            ), //
          ], //
          for (final document in documents) ...[
            Gap.h8,
            AppDocumentRow(
              icon: document.icon,
              name: document.name,
              status: document.status,
              isAttached: document.isAttached,
              viewLabel: LocaleKeys.commonView.tr(),
              captureLabel: LocaleKeys.commonCapture.tr(),
              onView: () => onDocumentPressed?.call(document),
              onCapture: () => onDocumentPressed?.call(document),
            ),
          ],
        ],
      ),
    );
  }
}
