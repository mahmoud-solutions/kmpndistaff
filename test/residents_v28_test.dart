import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/widgets/app_person_hero_card.dart';
import 'package:kmpndi_staff/core/widgets/app_summary_card.dart';
import 'package:kmpndi_staff/features/residents/presentation/residents_routes.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_list_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_permissions_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_resident_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_restrict_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_unit_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_units_screen.dart';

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
    initialAppRoute = ResidentsRoutes.residents;
  });

  testWidgets(
    'v28: resident services — resident, restrict services, permissions, units, unit flow',
    (tester) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      initialAppRoute = ResidentsRoutes.residents;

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

      expect(find.byType(ResidentsListScreen), findsOneWidget);
      expect(find.text('عمر حسن'), findsOneWidget);
      expect(find.text('منى سعيد'), findsOneWidget);

      await tester.tap(find.text('عمر حسن'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsResidentScreen), findsOneWidget);
      expect(find.byType(AppPersonHeroCard), findsOneWidget);
      expect(find.text('ملف الساكن'), findsOneWidget);
      expect(find.text('الأسرة'), findsOneWidget);
      expect(find.text('4 أفراد'), findsOneWidget);
      expect(find.text('السيارات'), findsOneWidget);
      expect(find.text('سيارتان'), findsOneWidget);
      expect(find.text('التصاريح السارية'), findsOneWidget);
      expect(find.text('3 تصاريح'), findsOneWidget);
      expect(find.text('المستحقات'), findsOneWidget);
      expect(find.text('تقييد الخدمات'), findsOneWidget);
      expect(find.text('تعديل الصلاحيات'), findsOneWidget);

      await tester.tap(find.text('تقييد الخدمات'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsRestrictScreen), findsOneWidget);
      expect(find.text('السبب'), findsOneWidget);
      expect(find.text('مستحقات غير مسددة'), findsOneWidget);
      expect(find.text('مخالفة لائحة الكمبوند'), findsOneWidget);
      expect(find.text('الخدمات التي تتوقف'), findsOneWidget);
      expect(find.text('تصاريح الزوار'), findsOneWidget);
      expect(find.text('حجز المرافق'), findsOneWidget);
      expect(find.text('إضافة أفراد الأسرة'), findsOneWidget);
      expect(find.text('تسجيل السيارات'), findsOneWidget);

      await tester.tap(find.text('مخالفة لائحة الكمبوند'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('إضافة أفراد الأسرة'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('تقييد الخدمات').last);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsResidentScreen), findsOneWidget);

      await tester.tap(find.text('تعديل الصلاحيات'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsPermissionsScreen), findsOneWidget);
      expect(find.text('الصلاحيات'), findsOneWidget);
      expect(find.text('ما يستطيع فعله في تطبيق السكان'), findsOneWidget);
      expect(find.text('إصدار تصاريح الزوار'), findsOneWidget);
      expect(find.text('حجز المرافق'), findsOneWidget);
      expect(find.text('تسجيل السيارات'), findsOneWidget);
      expect(find.text('حفظ الصلاحيات'), findsOneWidget);

      await tester.tap(find.text('حفظ الصلاحيات'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsResidentScreen), findsOneWidget);

      // Navigate back to the Residents list tab
      await tester.tap(find.bySemanticsLabel('رجوع'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsListScreen), findsOneWidget);

      // Tap on the Units tab in the floating tab bar
      await tester.tap(find.bySemanticsLabel('الوحدات'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsUnitsScreen), findsOneWidget);
      expect(find.text('الوحدات'), findsAtLeastNWidgets(1));
      expect(find.text('كل وحدات الكمبوند'), findsOneWidget);
      expect(find.text('الكل'), findsOneWidget);
      expect(find.text('مسكونة'), findsOneWidget);
      expect(find.text('مؤجرة'), findsOneWidget);
      expect(find.text('فيلا 27'), findsOneWidget);
      expect(find.text('شقة 5ب'), findsOneWidget);
      expect(find.text('فيلا 31'), findsOneWidget);
      expect(find.text('شقة 9د'), findsOneWidget);

      await tester.tap(find.text('شقة 5ب'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsUnitScreen), findsOneWidget);
      expect(find.byType(AppSummaryCard), findsOneWidget);
      expect(find.text('الوحدة'), findsOneWidget);
      expect(find.text('شقة 5ب'), findsOneWidget);
      expect(find.text('مبنى 5، الدور 2'), findsOneWidget);
      expect(find.text('المالك: نادر سليم'), findsOneWidget);
      expect(find.text('المستأجر: كريم عادل'), findsOneWidget);
      expect(find.text('السكان المسجلون'), findsOneWidget);
      expect(find.text('3 أفراد'), findsOneWidget);
      expect(find.text('تعليق الوحدة'), findsOneWidget);
      expect(find.text('نقل الملكية'), findsOneWidget);
    },
  );
}
