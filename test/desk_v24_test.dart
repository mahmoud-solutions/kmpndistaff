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
import 'package:kmpndi_staff/core/widgets/app_card_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_chip_wrap.dart';
import 'package:kmpndi_staff/features/desk/presentation/desk_routes.dart';
import 'package:kmpndi_staff/features/desk/presentation/screens/desk_found_item_screen.dart';
import 'package:kmpndi_staff/features/desk/presentation/screens/desk_home_screen.dart';
import 'package:kmpndi_staff/features/desk/presentation/screens/desk_identity_screen.dart';
import 'package:kmpndi_staff/features/desk/presentation/screens/desk_lost_screen.dart';
import 'package:kmpndi_staff/features/desk/presentation/screens/desk_match_screen.dart';
import 'package:kmpndi_staff/features/desk/presentation/screens/desk_more_screen.dart';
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
    initialAppRoute = DeskRoutes.home;
  });

  testWidgets(
    'v24: front desk found item, match, identity check, and more sign out flow',
    (tester) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      initialAppRoute = DeskRoutes.home;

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

      expect(find.byType(DeskHomeScreen), findsOneWidget);
      expect(find.text('وجدت شيئًا'), findsOneWidget);

      await tester.tap(find.text('وجدت شيئًا'));
      await tester.pumpAndSettle();

      expect(find.byType(DeskFoundItemScreen), findsOneWidget);
      expect(find.byType(AppSelectableChipWrap), findsNWidgets(2));
      expect(find.text('محفظة'), findsOneWidget);
      expect(find.text('حقيبة'), findsOneWidget);
      expect(find.text('الدرج 2'), findsOneWidget);
      expect(find.text('إضافة صورة'), findsOneWidget);
      expect(find.text('حفظ في المفقودات'), findsOneWidget);

      await tester.tap(find.text('حفظ في المفقودات'));
      await tester.pumpAndSettle();
      expect(find.byType(DeskHomeScreen), findsOneWidget);

      final lostTile = find.widgetWithText(AppLimeTile, '3');
      await tester.tap(lostTile);
      await tester.pumpAndSettle();

      expect(find.byType(DeskLostScreen), findsOneWidget);
      expect(
          find.descendant(
              of: find.byType(AppPageHeader), matching: find.text('المفقودات')),
          findsOneWidget);
      expect(find.text('هالة يوسف تسأل عن حقيبة زرقاء'), findsOneWidget);

      final matchButton = find.descendant(
        of: find.byType(DeskLostScreen),
        matching: find.byType(AppCardPillButton),
      );
      expect(matchButton, findsOneWidget);
      await tester.tap(matchButton);
      await tester.pumpAndSettle();

      expect(find.byType(DeskMatchScreen), findsOneWidget);
      expect(find.text('ما وصفته هالة يوسف'), findsOneWidget);
      expect(find.text('فيلا 33'), findsOneWidget);
      expect(find.text('حقيبة زرقاء'), findsOneWidget);
      expect(find.text('ليست هي'), findsOneWidget);
      expect(find.text('التحقق من الهوية'), findsOneWidget);

      await tester.tap(find.text('ليست هي'));
      await tester.pumpAndSettle();
      expect(find.byType(DeskLostScreen), findsOneWidget);

      await tester.tap(matchButton);
      await tester.pumpAndSettle();
      expect(find.byType(DeskMatchScreen), findsOneWidget);

      await tester.tap(find.text('التحقق من الهوية'));
      await tester.pumpAndSettle();

      expect(find.byType(DeskIdentityScreen), findsOneWidget);
      expect(find.text('هالة يوسف'), findsOneWidget);
      expect(find.text('مالكة، فيلا 33'), findsOneWidget);
      expect(find.text('هل تطابق بطاقة الهوية هذه البيانات؟'), findsOneWidget);
      expect(find.text('غير مطابقة'), findsOneWidget);
      expect(find.text('تسليم الحقيبة'), findsOneWidget);

      await tester.tap(find.text('غير مطابقة'));
      await tester.pumpAndSettle();
      expect(find.byType(DeskMatchScreen), findsOneWidget);

      await tester.tap(find.text('التحقق من الهوية'));
      await tester.pumpAndSettle();
      expect(find.byType(DeskIdentityScreen), findsOneWidget);

      await tester.tap(find.text('تسليم الحقيبة'));
      await tester.pumpAndSettle();
      expect(find.byType(DeskLostScreen), findsOneWidget);

      rootNavigatorKey.currentContext!.go('/desk/more');
      await tester.pumpAndSettle();

      expect(find.byType(DeskMoreScreen), findsOneWidget);
      expect(find.text('تسجيل الخروج'), findsOneWidget);

      await tester.tap(find.text('تسجيل الخروج'));
      await tester.pumpAndSettle();

      expect(find.text('تسجيل الخروج؟'), findsOneWidget);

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
