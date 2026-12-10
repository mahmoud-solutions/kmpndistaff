import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_floating_sheet_frame.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_progress_ring.dart';
import 'package:kmpndi_staff/core/widgets/app_scan_viewfinder.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_summary_card.dart';
import 'package:kmpndi_staff/features/facilities/presentation/facilities_routes.dart';
import 'package:kmpndi_staff/features/facilities/presentation/screens/facilities_close_screen.dart';
import 'package:kmpndi_staff/features/facilities/presentation/screens/facilities_counter_screen.dart';
import 'package:kmpndi_staff/features/facilities/presentation/screens/facilities_facility_screen.dart';
import 'package:kmpndi_staff/features/facilities/presentation/screens/facilities_list_screen.dart';
import 'package:kmpndi_staff/features/facilities/presentation/screens/facilities_more_screen.dart';
import 'package:kmpndi_staff/features/facilities/presentation/screens/facilities_scan_result_screen.dart';
import 'package:kmpndi_staff/features/facilities/presentation/screens/facilities_scanner_screen.dart';
import 'package:kmpndi_staff/features/facilities/presentation/screens/facilities_today_screen.dart';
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
    initialAppRoute = FacilitiesRoutes.list;
  });

  testWidgets(
    'v26: facilities officer full flow (facilities, facility, counter, close facility, close confirm sheet, today counter, more sign out)',
    (tester) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      initialAppRoute = FacilitiesRoutes.list;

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

      expect(find.byType(FacilitiesListScreen), findsOneWidget);
      expect(find.text('المرافق'), findsAtLeastNWidgets(1));
      expect(find.text('حمام السباحة'), findsOneWidget);
      expect(find.text('صالة النادي'), findsOneWidget);

      await tester.tap(find.text('حمام السباحة'));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesFacilityScreen), findsOneWidget);
      expect(find.text('12 شخصًا داخل الآن'), findsOneWidget);
      expect(find.text('السعة 40 شخصًا'), findsOneWidget);

      await tester.tap(find.byType(AppSummaryCard));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesCounterScreen), findsOneWidget);
      expect(find.byType(AppProgressRing), findsOneWidget);
      expect(find.text('12'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppPrimaryButton, 'تسجيل دخول'));
      await tester.pumpAndSettle();
      expect(find.text('13'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppSecondaryButton, 'تسجيل خروج'));
      await tester.pumpAndSettle();
      expect(find.text('12'), findsOneWidget);

      await tester.tap(find
          .descendant(
              of: find.byType(AppBackRow),
              matching: find.byType(GestureDetector))
          .first);
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesFacilityScreen), findsOneWidget);

      await tester.tap(find.widgetWithText(AppPrimaryButton, 'تسجيل حضور'));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesScannerScreen), findsOneWidget);

      await tester.tap(find.byType(AppScanViewfinder));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesScanResultScreen), findsOneWidget);

      await tester.tap(find
          .descendant(
              of: find.byType(AppBackRow),
              matching: find.byType(GestureDetector))
          .first);
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesScannerScreen), findsOneWidget);

      await tester.tap(find
          .descendant(
              of: find.byType(AppBackRow),
              matching: find.byType(GestureDetector))
          .first);
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesFacilityScreen), findsOneWidget);

      await tester.tap(find.widgetWithText(AppSecondaryButton, 'إغلاق المرفق'));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesCloseScreen), findsOneWidget);
      expect(find.text('إغلاق ملعب التنس'), findsOneWidget);

      await tester
          .tap(find.widgetWithText(AppPrimaryButton, 'إغلاق ملعب التنس'));
      await tester.pumpAndSettle();
      expect(find.byType(AppFloatingSheetFrame), findsOneWidget);
      expect(find.text('رجوع'), findsOneWidget);
      expect(find.text('تأكيد الإغلاق'), findsOneWidget);

      await tester.tap(find.text('رجوع'));
      await tester.pumpAndSettle();
      expect(find.byType(AppFloatingSheetFrame), findsNothing);
      expect(find.byType(FacilitiesCloseScreen), findsOneWidget);

      await tester
          .tap(find.widgetWithText(AppPrimaryButton, 'إغلاق ملعب التنس'));
      await tester.pumpAndSettle();
      expect(find.byType(AppFloatingSheetFrame), findsOneWidget);

      await tester.tap(find.text('تأكيد الإغلاق'));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesListScreen), findsOneWidget);

      rootNavigatorKey.currentContext!.go(FacilitiesRoutes.today);
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesTodayScreen), findsOneWidget);

      await tester.tap(find.widgetWithText(AppLimeTile, 'في حمام السباحة'));
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesCounterScreen), findsOneWidget);

      await tester.tap(find
          .descendant(
              of: find.byType(AppBackRow),
              matching: find.byType(GestureDetector))
          .first);
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesTodayScreen), findsOneWidget);

      rootNavigatorKey.currentContext!.go('/facilities/more');
      await tester.pumpAndSettle();
      expect(find.byType(FacilitiesMoreScreen), findsOneWidget);

      await tester.tap(find.widgetWithText(AppSecondaryButton, 'تسجيل الخروج'));
      await tester.pumpAndSettle();
      expect(find.byType(AppFloatingSheetFrame), findsOneWidget);
      expect(find.text('تسجيل الخروج؟'), findsOneWidget);
      expect(find.text('إلغاء'), findsOneWidget);

      final confirmSignOut = find.descendant(
        of: find.byType(AppPrimaryButton),
        matching: find.text('تسجيل الخروج'),
      );
      await tester.tap(confirmSignOut);
      await tester.pumpAndSettle();
      expect(find.byType(RolePickerScreen), findsOneWidget);
    },
  );
}
