import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import 'app_floating_tab_bar_item.dart';
import 'app_tab_item_data.dart';

class AppFloatingTabBar extends StatelessWidget {
  const AppFloatingTabBar(
      {super.key,
      required this.items,
      required this.currentIndex,
      required this.onTap});

  final List<AppTabItemData> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpace.s16,
        0,
        AppSpace.s16,
        bottomInset > 0 ? bottomInset : AppSizes.tabBarBottom,
      ),
      child: Container(
        height: AppSizes.tabBarHeight,
        padding: EdgeInsets.all(AppSpace.s12),
        decoration: BoxDecoration(
            border: context.palette.cardBorder, //
            color: context.palette.tabBar, borderRadius: AppRadii.pillAll),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < items.length; i++)
              AppFloatingTabBarItem(
                  data: items[i],
                  isActive: i == currentIndex,
                  onTap: () => onTap(i)),
          ],
        ),
      ),
    );
  }
}
