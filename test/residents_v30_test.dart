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
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_ad_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_inbox_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_tenant_request_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_transfer_buyer_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_transfer_contract_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_transfer_seller_screen.dart';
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
    'v30: resident services — transfer seller, buyer, contract, confirm, classified ad, tenant request enable flow',
    (tester) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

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

      final transferBtn = find.text('نقل الملكية');
      expect(transferBtn, findsOneWidget);
      await tester.tap(transferBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsTransferSellerScreen), findsOneWidget);
      expect(find.text('الخطوة 1 من 3'), findsOneWidget);
      expect(find.text('البائع'), findsOneWidget);
      expect(find.text('براءة الذمة'), findsOneWidget);
      expect(find.text('لا توجد مستحقات'), findsOneWidget);

      final nextBuyerBtn = find.text('التالي: بيانات المشتري');
      expect(nextBuyerBtn, findsOneWidget);
      await tester.tap(nextBuyerBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsTransferBuyerScreen), findsOneWidget);
      expect(find.text('الخطوة 2 من 3: المشتري'), findsOneWidget);
      expect(find.text('هشام فؤاد'), findsOneWidget);
      expect(find.text('صوّر ظهر بطاقة المشتري للمتابعة'), findsOneWidget);

      final nextContractFinder =
          find.widgetWithText(AppPrimaryButton, 'التالي: العقد');
      expect(nextContractFinder, findsOneWidget);
      final nextContractWidget =
          tester.widget<AppPrimaryButton>(nextContractFinder);
      expect(nextContractWidget.onPressed, isNull);

      final capturePill = find.text('تصوير');
      expect(capturePill, findsOneWidget);
      await tester.tap(capturePill);
      await tester.pumpAndSettle();

      expect(find.text('صُوّرت الآن'), findsNWidgets(2));
      expect(find.text('صوّر ظهر بطاقة المشتري للمتابعة'), findsNothing);

      final nextContractWidgetEnabled =
          tester.widget<AppPrimaryButton>(nextContractFinder);
      expect(nextContractWidgetEnabled.onPressed, isNotNull);

      await tester.tap(nextContractFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsTransferContractScreen), findsOneWidget);
      expect(find.text('الخطوة 3 من 3: العقد'), findsOneWidget);
      expect(find.text('عقد بيع'), findsOneWidget);
      expect(find.text('1 نوفمبر 2026'), findsOneWidget);

      final reviewBtn = find.widgetWithText(AppPrimaryButton, 'مراجعة النقل');
      expect(reviewBtn, findsOneWidget);
      await tester.tap(reviewBtn);
      await tester.pumpAndSettle();

      expect(find.text('تأكيد نقل الملكية'), findsOneWidget);
      expect(find.textContaining('هشام فؤاد'), findsOneWidget);

      final confirmBtn =
          find.widgetWithText(AppPrimaryButton, 'تأكيد نقل الملكية');
      expect(confirmBtn, findsOneWidget);
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsUnitScreen), findsOneWidget);

      rootNavigatorKey = GlobalKey<NavigatorState>();
      initialAppRoute = ResidentsRoutes.inbox;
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

      expect(find.byType(ResidentsInboxScreen), findsOneWidget);

      final adRow = find.text('إعلان مبوّب للموافقة');
      expect(adRow, findsOneWidget);
      await tester.tap(adRow);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsAdScreen), findsOneWidget);
      expect(find.text('دراجة أطفال للبيع'), findsOneWidget);
      expect(find.textContaining('1,500'), findsOneWidget);

      final publishBtn = find.widgetWithText(AppPrimaryButton, 'نشر الإعلان');
      expect(publishBtn, findsOneWidget);
      await tester.tap(publishBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsInboxScreen), findsOneWidget);

      final tenantRequestRow = find.text('طلب إضافة مستأجر');
      expect(tenantRequestRow, findsOneWidget);
      await tester.tap(tenantRequestRow);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsTenantRequestScreen), findsOneWidget);
      final approveFinder =
          find.widgetWithText(AppPrimaryButton, 'اعتماد المستأجر');
      expect(approveFinder, findsOneWidget);
      expect(tester.widget<AppPrimaryButton>(approveFinder).onPressed, isNull);

      final captureLeasePill = find.text('تصوير');
      expect(captureLeasePill, findsOneWidget);
      await tester.tap(captureLeasePill);
      await tester.pumpAndSettle();

      expect(
          tester.widget<AppPrimaryButton>(approveFinder).onPressed, isNotNull);
      await tester.tap(approveFinder);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsInboxScreen), findsOneWidget);
    },
  );
}
