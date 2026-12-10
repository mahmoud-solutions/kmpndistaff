import 'package:flutter/widgets.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_loading_spinner.dart';
import 'splash_brand_widget.dart';
import 'splash_redirect_widget.dart';

class SplashBody extends StatelessWidget {
  const SplashBody({super.key, this.onFinished});

  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context) {
    return SplashRedirectWidget(
      delay: AppConstants.splashDuration,
      onFinished: onFinished,
      child: Stack(
        children: [
          const Center(child: SplashBrandWidget()),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: AppSizes.splashSpinnerBottom +
                MediaQuery.paddingOf(context).bottom,
            child: const Center(child: AppLoadingSpinner()),
          ),
        ],
      ),
    );
  }
}
