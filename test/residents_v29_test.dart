import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/features/residents/presentation/residents_routes.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_inbox_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_owner_record_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_suspend_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_tenant_record_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_tenant_request_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_unit_screen.dart';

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
    initialAppRoute = ResidentsRoutes.inbox;
  });

  testWidgets(
    'v29: resident services — tenant request from inbox, owner record, tenant record, suspend unit flow',
    (tester) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      initialAppRoute = ResidentsRoutes.inbox;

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

      expect(find.byType(ResidentsInboxScreen), findsOneWidget);
      expect(find.text('طلب إضافة مستأجر'), findsOneWidget);

      await tester.tap(find.text('طلب إضافة مستأجر'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsTenantRequestScreen), findsOneWidget);
      expect(find.text('طلب إضافة مستأجر'), findsAtLeastNWidgets(1));
      expect(find.text('مستأجر جديد لـشقة 5ب'), findsOneWidget);
      expect(find.text('الرقم القومي'), findsOneWidget);
      expect(find.textContaining('8821'), findsOneWidget);
      expect(find.text('مدة الإيجار'), findsOneWidget);
      expect(find.text('سنتان، حتى مارس 2028'), findsOneWidget);
      expect(find.text('أفراد الأسرة'), findsOneWidget);
      expect(find.text('3 أفراد'), findsOneWidget);
      expect(find.text('المستندات'), findsOneWidget);
      expect(find.text('صورة البطاقة، الوجه'), findsOneWidget);
      expect(find.text('صورة البطاقة، الظهر'), findsOneWidget);
      expect(find.text('عقد الإيجار'), findsOneWidget);
      expect(find.text('أرسلها المالك'), findsNWidgets(2));
      expect(find.text('لم يُرفع بعد'), findsOneWidget);
      expect(find.text('عرض'), findsNWidgets(2));
      expect(find.text('تصوير'), findsOneWidget);
      expect(find.text('طلب عقد الإيجار من المالك'), findsOneWidget);
      expect(find.text('اعتماد المستأجر'), findsOneWidget);

      final approveButton = tester.widget<AppPrimaryButton>(
        find.widgetWithText(AppPrimaryButton, 'اعتماد المستأجر'),
      );
      expect(approveButton.onPressed, isNull);

      await tester.tap(find.text('طلب عقد الإيجار من المالك'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsInboxScreen), findsOneWidget);

      // Navigate to Unit Screen
      rootNavigatorKey = GlobalKey<NavigatorState>();
      initialAppRoute = ResidentsRoutes.unit('flat-5b');

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: AppLocales.supported,
          path: AppLocales.translationsPath,
          fallbackLocale: AppLocales.arabic,
          startLocale: AppLocales.arabic,
          child: KmpndiStaffApp(key: UniqueKey()),
        ),
      );
      await tester
          .runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsUnitScreen), findsOneWidget);
      expect(find.text('المالك: نادر سليم'), findsOneWidget);
      expect(find.text('المستأجر: كريم عادل'), findsOneWidget);

      await tester.tap(find.text('المالك: نادر سليم'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsOwnerRecordScreen), findsOneWidget);
      expect(find.text('بيانات المالك'), findsOneWidget);
      expect(find.text('مالك شقة 5ب'), findsOneWidget);
      expect(find.text('الرقم القومي'), findsOneWidget);
      expect(find.textContaining('4417'), findsOneWidget);
      expect(find.text('سند الملكية'), findsOneWidget);
      expect(find.text('عقد بيع من المطوّر'), findsOneWidget);
      expect(find.text('تاريخ الاستلام'), findsOneWidget);
      expect(find.text('12 يناير 2024'), findsOneWidget);
      expect(find.text('المستندات'), findsOneWidget);
      expect(find.text('عقد البيع'), findsOneWidget);
      expect(find.text('من المطوّر، 6 صفحات'), findsOneWidget);
      expect(find.text('عرض'), findsNWidgets(3));

      await tester.tap(find.bySemanticsLabel('رجوع'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsUnitScreen), findsOneWidget);

      await tester.tap(find.text('المستأجر: كريم عادل'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsTenantRecordScreen), findsOneWidget);
      expect(find.text('بيانات المستأجر'), findsOneWidget);
      expect(find.text('مستأجر شقة 5ب'), findsOneWidget);
      expect(find.text('مدة الإيجار'), findsOneWidget);
      expect(find.text('سنتان، حتى مارس 2028'), findsOneWidget);
      expect(find.text('أفراد الأسرة'), findsOneWidget);
      expect(find.text('3 أفراد'), findsOneWidget);
      expect(find.text('عقد الإيجار'), findsOneWidget);
      expect(find.text('موقع من الطرفين'), findsOneWidget);
      expect(find.text('إنهاء الإيجار'), findsOneWidget);

      await tester.tap(find.text('إنهاء الإيجار'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsUnitScreen), findsOneWidget);

      await tester.tap(find.text('تعليق الوحدة'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsSuspendScreen), findsOneWidget);
      expect(find.text('شقة 9د'), findsOneWidget);
      expect(find.text('شاغرة، المالكة هبة رضا'), findsOneWidget);
      expect(find.text('أعمال تشطيب'), findsOneWidget);
      expect(find.text('نزاع قانوني'), findsOneWidget);
      expect(find.text('غير مباعة'), findsOneWidget);
      expect(find.text('اليوم'), findsOneWidget);
      expect(find.text('30 نوفمبر 2026'), findsOneWidget);

      await tester.tap(find.text('نزاع قانوني'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(AppPrimaryButton, 'تعليق الوحدة'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsUnitScreen), findsOneWidget);
    },
  );
}
