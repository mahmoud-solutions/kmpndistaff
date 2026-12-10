import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_star_rating.dart';
import 'package:kmpndi_staff/features/followup/presentation/followup_routes.dart';
import 'package:kmpndi_staff/features/followup/presentation/screens/followup_by_technician_screen.dart';
import 'package:kmpndi_staff/features/followup/presentation/screens/followup_home_screen.dart';
import 'package:kmpndi_staff/features/followup/presentation/screens/followup_more_screen.dart';
import 'package:kmpndi_staff/features/followup/presentation/screens/followup_rating_screen.dart';
import 'package:kmpndi_staff/features/followup/presentation/screens/followup_ratings_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:kmpndi_staff/features/planner/presentation/planner_routes.dart';
import 'package:kmpndi_staff/features/planner/presentation/screens/planner_more_screen.dart';
import 'package:kmpndi_staff/features/role_picker/presentation/screens/role_picker_screen.dart';

Future<void> loadTestFonts() async {
  final fontData = File('assets/fonts/Cairo-Regular.ttf').readAsBytesSync();
  final fontLoader = FontLoader('Cairo');
  fontLoader.addFont(Future.value(ByteData.view(fontData.buffer)));
  await fontLoader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    EasyLocalization.logger.enableLevels = [];
    await loadTestFonts();
  });

  setUp(() {
    rootNavigatorKey = GlobalKey<NavigatorState>();
    initialAppRoute = AppRoutes.splash;
  });

  testWidgets(
    'v22: followup officer full flow, star rating widget, and planner sign out',
    (tester) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      initialAppRoute = FollowupRoutes.home;

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: AppLocales.supported,
          path: AppLocales.translationsPath,
          fallbackLocale: AppLocales.arabic,
          startLocale: AppLocales.arabic,
          child: const KmpndiStaffApp(),
        ),
      );
      await tester
          .runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(FollowupHomeScreen), findsOneWidget);
      expect(find.text('3.8'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.byType(AppLimeTile), findsNWidgets(2));

      await tester.tap(find.text('التقييمات حسب الفني'));
      await tester.pumpAndSettle();
      expect(find.byType(FollowupByTechnicianScreen), findsOneWidget);
      expect(find.text('هذا الشهر'), findsOneWidget);
      expect(find.text('آخر 3 أشهر'), findsOneWidget);
      expect(find.textContaining('3.9'), findsOneWidget);
      expect(find.textContaining('4.8'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('رجوع'));
      await tester.pumpAndSettle();
      expect(find.byType(FollowupHomeScreen), findsOneWidget);

      await tester.tap(find.text('مراجعة'));
      await tester.pumpAndSettle();
      expect(find.byType(FollowupRatingScreen), findsOneWidget);
      expect(find.text('نجمتان من 5'), findsOneWidget);
      expect(find.byType(AppStarRating), findsOneWidget);
      expect(find.text('إغلاق دون إعادة'), findsOneWidget);
      expect(find.text('إعادة فتح المهمة'), findsOneWidget);

      await tester.tap(find.text('إعادة فتح المهمة'));
      await tester.pumpAndSettle();
      expect(find.byType(FollowupHomeScreen), findsOneWidget);

      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();
      expect(find.byType(FollowupRatingsScreen), findsOneWidget);
      expect(find.text('الكل'), findsOneWidget);
      expect(find.text('منخفضة'), findsOneWidget);
      expect(find.byType(AppListRowCard), findsNWidgets(4));

      await tester.tap(find.byType(AppListRowCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(FollowupRatingScreen), findsOneWidget);

      await tester.tap(find.text('إغلاق دون إعادة'));
      await tester.pumpAndSettle();
      expect(find.byType(FollowupRatingsScreen), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('المزيد'));
      await tester.pumpAndSettle();
      expect(find.byType(FollowupMoreScreen), findsOneWidget);
      expect(find.text('تسجيل الخروج'), findsOneWidget);

      await tester.tap(find.text('تسجيل الخروج'));
      await tester.pumpAndSettle();
      expect(find.text('تسجيل الخروج؟'), findsOneWidget);
      expect(
        find.text('ستعود إلى اختيار الدور، وتبقى بيانات ورديتك محفوظة'),
        findsOneWidget,
      );

      final confirmButtons = find.widgetWithText(
        AppPrimaryButton,
        'تسجيل الخروج',
      );
      expect(confirmButtons, findsOneWidget);
      await tester.tap(confirmButtons);
      await tester.pumpAndSettle();
      expect(find.byType(RolePickerScreen), findsOneWidget);

      rootNavigatorKey.currentContext!.go(PlannerRoutes.more);
      await tester.pumpAndSettle();
      expect(find.byType(PlannerMoreScreen), findsOneWidget);

      final plannerSignOutBtn = find.widgetWithText(
        AppSecondaryButton,
        'تسجيل الخروج',
      );
      expect(plannerSignOutBtn, findsOneWidget);
      await tester.tap(plannerSignOutBtn);
      await tester.pumpAndSettle();

      expect(find.text('تسجيل الخروج؟'), findsOneWidget);
      expect(
        find.text('ستعود إلى اختيار الدور، وتبقى بيانات ورديتك محفوظة'),
        findsOneWidget,
      );

      final plannerConfirmBtn = find.widgetWithText(
        AppPrimaryButton,
        'تسجيل الخروج',
      );
      await tester.tap(plannerConfirmBtn);
      await tester.pumpAndSettle();
      expect(find.byType(RolePickerScreen), findsOneWidget);
    },
  );
}
