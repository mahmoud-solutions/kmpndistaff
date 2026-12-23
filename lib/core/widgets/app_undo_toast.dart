import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';
import 'app_surface_scope.dart';
import 'app_text_link.dart';

class AppUndoToast extends StatelessWidget {
  const AppUndoToast(
      {super.key, required this.message, this.undoLabel, this.onUndo});

  final String message;
  final String? undoLabel;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceScope(
      surface: AppSurface.light,
      child: Builder(
        builder: (context) => Container(
          height: AppSizes.toastHeight,
          padding: EdgeInsets.symmetric(horizontal: AppSpace.s12),
          decoration: BoxDecoration(
              border: context.palette.cardBorder, //
              color: context.palette.sheet, borderRadius: AppRadii.pillAll),
          child: Row(
            children: [
              Container(
                width: AppSpace.s32,
                height: AppSpace.s32,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: AppColors.ink, shape: BoxShape.circle),
                child: Icon(AppIcons.check,
                    size: AppSizes.iconSmall, color: AppColors.lime),
              ),
              Gap.w12,
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.labelStrong.tint(context.palette.text),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                ),
              ),
              if (onUndo != null && undoLabel != null)
                AppTextLink(label: undoLabel!, onPressed: onUndo),
            ],
          ),
        ),
      ),
    );
  }
}
