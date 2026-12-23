import 'package:flutter/widgets.dart';

import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/widgets/app_filter_chip.dart';

class FinanceIssueChipsRowWidget extends StatelessWidget {
  const FinanceIssueChipsRowWidget({
    super.key,
    required this.codes,
    required this.selectedCode,
    required this.labelOf,
    required this.onSelected,
    this.iconOf,
  });

  final List<String> codes;
  final String selectedCode;
  final String Function(String code) labelOf;
  final IconData Function(String code)? iconOf;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final code in codes) ...[
          if (code != codes.first) Gap.w8,
          Expanded(
            child: AppFilterChip(
              label: labelOf(code),
              icon: iconOf?.call(code),
              isSelected: code == selectedCode,
              isOnCard: true,
              onTap: () => onSelected(code),
            ),
          ),
        ],
      ],
    );
  }
}
