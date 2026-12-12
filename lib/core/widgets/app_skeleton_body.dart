import 'package:flutter/widgets.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import 'app_list_row_card.dart';
import 'app_page_header.dart';

/// The loading state of a backend screen: the shapes of a list screen (a
/// header and a few row cards), drawn as shimmering bones in place of a
/// spinner, so the layout does not jump when the data arrives.
class AppSkeletonBody extends StatelessWidget {
  const AppSkeletonBody({super.key, this.showsHeader = true, this.rows = 6});

  /// Tab screens have a page header; screens with a back row do not.
  final bool showsHeader;
  final int rows;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Skeletonizer(
      enabled: true,
      ignorePointers: true,
      effect: ShimmerEffect(
          baseColor: palette.field, highlightColor: palette.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showsHeader)
            const AppPageHeader(
                title: 'عنوان الشاشة', subtitle: 'سطر وصف قصير للشاشة'),
          Padding(
            padding: AppSpace.screenHorizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < rows; i++) ...[
                  if (i > 0) Gap.h8,
                  const AppListRowCard(
                    letter: 'م',
                    title: 'اسم يظهر هنا',
                    subtitle: 'سطر تفاصيل أقصر',
                    showsChevron: false,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
