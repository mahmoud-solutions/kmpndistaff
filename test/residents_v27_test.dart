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
import 'package:kmpndi_staff/core/widgets/app_person_hero_card.dart';
import 'package:kmpndi_staff/core/widgets/app_photo_placeholder.dart';
import 'package:kmpndi_staff/features/residents/presentation/residents_routes.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_id_review_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_inbox_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_list_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_registration_screen.dart';
import 'package:kmpndi_staff/features/residents/presentation/screens/residents_reject_screen.dart';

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
    'v27: residents officer full flow (inbox, registration, id review, reject, activate, residents list)',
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
      expect(find.text('صباح الخير، سلمى'), findsOneWidget);
      expect(find.text('طلبات للمراجعة'), findsOneWidget); //
      expect(find.text('شكاوى مفتوحة'), findsOneWidget);
      expect(find.text('يحتاج إلى قرارك'), findsNothing); //
      expect(find.text('طلبات التسجيل'), findsOneWidget); //
      expect(find.text('طلبات المستأجرين'), findsOneWidget); //
      expect(find.text('طلبات أفراد الأسرة'), findsOneWidget); //
      expect(find.text('الإعلانات المبوبة'), findsOneWidget); //

      rootNavigatorKey.currentContext! //
          .push(ResidentsRoutes.registration('youssef-nabil')); //
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsRegistrationScreen), findsOneWidget);
      expect(find.byType(AppPersonHeroCard), findsOneWidget);
      expect(find.text('يوسف نبيل'), findsOneWidget);
      expect(find.text('يرغب في التسجيل مالكًا لـفيلا 31'), findsOneWidget);
      expect(find.text('رمز الدعوة'), findsOneWidget);
      expect(find.text('الرقم القومي'), findsOneWidget);
      expect(find.text('حساب آخر بالبطاقة نفسها'), findsOneWidget);
      expect(find.text('طلب معلومات'), findsOneWidget);
      expect(find.text('مراجعة البطاقة'), findsOneWidget);

      await tester.tap(find.text('مراجعة البطاقة'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsIdReviewScreen), findsOneWidget);
      expect(find.byType(AppPhotoPlaceholder), findsOneWidget);
      expect(find.text('الوجه'), findsOneWidget);
      expect(find.text('الظهر'), findsOneWidget);
      expect(find.text('الاسم'), findsOneWidget);
      expect(find.text('تاريخ الميلاد'), findsOneWidget);
      expect(find.text('الصلاحية'), findsOneWidget);
      expect(find.text('رفض'), findsOneWidget);
      expect(find.text('تفعيل الحساب'), findsOneWidget);

      await tester.tap(find.text('الظهر'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('رفض'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsRejectScreen), findsOneWidget);
      expect(find.text('سبب الرفض'), findsOneWidget);
      expect(find.text('الصورة غير واضحة'), findsOneWidget);
      expect(find.text('البطاقة منتهية الصلاحية'), findsOneWidget);
      expect(find.text('البيانات مختلفة'), findsOneWidget);
      expect(find.text('الرسالة إلى الساكن'), findsOneWidget);
      expect(find.text('إرسال الرفض'), findsOneWidget);

      await tester.tap(find.text('البطاقة منتهية الصلاحية'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('إرسال الرفض'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsInboxScreen), findsOneWidget);

      rootNavigatorKey.currentContext! //
          .push(ResidentsRoutes.registration('youssef-nabil')); //
      await tester.pumpAndSettle();
      await tester.tap(find.text('مراجعة البطاقة'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('تفعيل الحساب'));
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsInboxScreen), findsOneWidget);

      rootNavigatorKey.currentContext!.go(ResidentsRoutes.residents);
      await tester.pumpAndSettle();

      expect(find.byType(ResidentsListScreen), findsOneWidget);
      expect(find.text('السكان'), findsWidgets);
      expect(find.text('كل سكان ماريسي نورث'), findsOneWidget);
      expect(find.text('الكل'), findsOneWidget);
      expect(find.text('ملاك'), findsOneWidget);
      expect(find.text('مستأجرون'), findsOneWidget);
      expect(find.text('شركات'), findsOneWidget);
      expect(find.text('عمر حسن'), findsOneWidget);
      expect(find.text('منى سعيد'), findsOneWidget);
      expect(find.text('كريم عادل'), findsOneWidget);
      expect(find.text('سارة فهمي'), findsOneWidget);
    },
  );
}
