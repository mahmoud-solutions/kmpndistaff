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
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_selection_card.dart';
import 'package:kmpndi_staff/features/desk/presentation/desk_routes.dart';
import 'package:kmpndi_staff/features/desk/presentation/screens/desk_home_screen.dart';
import 'package:kmpndi_staff/features/desk/presentation/screens/desk_lost_screen.dart';
import 'package:kmpndi_staff/features/desk/presentation/screens/desk_new_parcel_screen.dart';
import 'package:kmpndi_staff/features/desk/presentation/screens/desk_parcel_screen.dart';
import 'package:kmpndi_staff/features/desk/presentation/screens/desk_parcels_screen.dart';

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
    'v23: front desk officer full flow (home, receive parcel, parcels, parcel, lost)',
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
      expect(find.text('صباح الخير، مي'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('استلام طرد'), findsOneWidget);
      expect(find.text('وجدت شيئًا'), findsOneWidget);

      final viewParcelButton = find.descendant(
        of: find.byType(DeskHomeScreen),
        matching: find.byType(AppCardPillButton),
      );
      expect(viewParcelButton, findsOneWidget);
      await tester.tap(viewParcelButton);
      await tester.pumpAndSettle();

      expect(find.byType(DeskParcelScreen), findsOneWidget);
      expect(find.text('طرد بوسطة لسارة فهمي'), findsOneWidget);
      expect(find.text('شقة 4أ'), findsOneWidget);
      expect(find.text('سارة فهمي'), findsOneWidget);
      expect(find.text('اتصال'), findsOneWidget);
      expect(find.text('تسليم الطرد'), findsOneWidget);

      final deliverButton = find.descendant(
        of: find.byType(DeskParcelScreen),
        matching: find.byType(AppPrimaryButton),
      );
      await tester.tap(deliverButton);
      await tester.pumpAndSettle();
      expect(find.byType(DeskHomeScreen), findsOneWidget);

      final receiveParcelButton = find.descendant(
        of: find.byType(DeskHomeScreen),
        matching: find.widgetWithText(AppSecondaryButton, 'استلام طرد'),
      );
      expect(receiveParcelButton, findsOneWidget);
      await tester.tap(receiveParcelButton);
      await tester.pumpAndSettle();

      expect(find.byType(DeskNewParcelScreen), findsOneWidget);
      expect(find.text('بوسطة'), findsOneWidget);
      expect(find.text('أرامكس'), findsOneWidget);
      expect(find.text('أمازون'), findsOneWidget);
      expect(find.byType(AppSelectionCard), findsNWidgets(3));

      await tester.tap(find.byType(AppSelectionCard).at(1));
      await tester.pumpAndSettle();

      final submitParcelButton = find.descendant(
        of: find.byType(DeskNewParcelScreen),
        matching: find.byType(AppPrimaryButton),
      );
      await tester.tap(submitParcelButton);
      await tester.pumpAndSettle();
      expect(find.byType(DeskHomeScreen), findsOneWidget);

      final parcelsTile = find.widgetWithText(AppLimeTile, '5');
      await tester.tap(parcelsTile);
      await tester.pumpAndSettle();

      expect(find.byType(DeskParcelsScreen), findsOneWidget);
      expect(
          find.descendant(
              of: find.byType(AppPageHeader), matching: find.text('الطرود')),
          findsOneWidget);
      expect(find.text('بانتظار التوصيل'), findsOneWidget);
      expect(find.byType(AppListRowCard), findsNWidgets(4));

      await tester.tap(find.text('عمر حسن'));
      await tester.pumpAndSettle();
      expect(find.byType(DeskParcelScreen), findsOneWidget);

      rootNavigatorKey.currentContext!.pop();
      await tester.pumpAndSettle();
      expect(find.byType(DeskParcelsScreen), findsOneWidget);

      rootNavigatorKey.currentContext!.go(DeskRoutes.lost);
      await tester.pumpAndSettle();

      expect(find.byType(DeskLostScreen), findsOneWidget);
      expect(
          find.descendant(
              of: find.byType(AppPageHeader), matching: find.text('المفقودات')),
          findsOneWidget);
      expect(find.text('هالة يوسف تسأل عن حقيبة زرقاء'), findsOneWidget);
      expect(find.text('مطابقة'), findsOneWidget);
      expect(find.text('محفوظة'), findsOneWidget);
      expect(find.text('تم التسليم'), findsOneWidget);
      expect(find.byType(AppListRowCard), findsNWidgets(3));
    },
  );
}
