import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/widgets/app_bar_chart.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_data.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_list.dart';
import 'package:kmpndi_staff/core/widgets/app_round_icon_button.dart';
import 'package:kmpndi_staff/core/widgets/app_selection_card.dart';
import 'package:kmpndi_staff/core/widgets/app_shortcut_chip_row.dart';
import 'package:kmpndi_staff/features/role_picker/presentation/screens/role_picker_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_camera_live_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_cameras_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_handovers_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_home_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_recording_request_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/screens/security_report_screen.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_camera_live/security_camera_live_body.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_cameras/security_cameras_camera_card_widget.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_handovers/security_handovers_list_widget.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_handovers/security_handovers_summary_card_widget.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_recording/security_recording_body.dart';
import 'package:kmpndi_staff/features/security/presentation/widgets/security_report/security_report_body.dart';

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

  testWidgets(
      'v15: security supervisor handovers, cameras, camera live, recording, report',
      (tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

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
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.byType(RolePickerScreen), findsOneWidget);
    await tester.tap(find.text('مشرف الأمن'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الدخول ببصمة الوجه'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ابدأ الوردية'));
    await tester.pumpAndSettle();

    expect(find.byType(SecurityHomeScreen), findsOneWidget);

    final camerasShortcut = find.text('الكاميرات');
    expect(camerasShortcut, findsOneWidget);
    await tester.tap(camerasShortcut);
    await tester.pumpAndSettle();

    expect(find.byType(SecurityCamerasScreen), findsOneWidget);
    expect(find.text('كاميرا البوابة 2 متوقفة'), findsOneWidget);
    expect(find.byType(SecurityCamerasCameraCardWidget), findsNWidgets(3));

    final openButtons = find.text('فتح');
    expect(openButtons, findsNWidgets(3));
    await tester.tap(openButtons.first);
    await tester.pumpAndSettle();

    expect(find.byType(SecurityCameraLiveScreen), findsOneWidget);
    expect(find.byType(SecurityCameraLiveBody), findsOneWidget);
    expect(find.text('البث المباشر يظهر هنا'), findsOneWidget);
    expect(find.text('حفظ لقطة'), findsOneWidget);
    expect(find.text('طلب تسجيل'), findsOneWidget);

    await tester.tap(find.text('طلب تسجيل'));
    await tester.pumpAndSettle();

    expect(find.byType(SecurityRecordingRequestScreen), findsOneWidget);
    expect(find.byType(SecurityRecordingBody), findsOneWidget);
    expect(find.byType(AppChoiceList), findsOneWidget);
    expect(find.text('البوابة 2، الموقف الخارجي'), findsOneWidget);
    expect(find.text('02:30'), findsOneWidget);
    expect(find.text('03:00'), findsOneWidget);
    expect(find.text('البلاغ المرتبط'), findsOneWidget);
    expect(find.text('إرسال الطلب'), findsOneWidget);

    await tester.tap(find.text('إرسال الطلب'));
    await tester.pumpAndSettle();

    expect(find.byType(SecurityCameraLiveScreen), findsOneWidget);

    await tester.tap(find.byType(AppRoundIconButton));
    await tester.pumpAndSettle();

    expect(find.byType(SecurityCamerasScreen), findsOneWidget);

    await tester.tap(find.byType(AppRoundIconButton));
    await tester.pumpAndSettle();

    expect(find.byType(SecurityHomeScreen), findsOneWidget);

    final handoversShortcut = find.text('تسليم الورديات');
    expect(handoversShortcut, findsOneWidget);
    await tester.tap(handoversShortcut);
    await tester.pumpAndSettle();

    expect(find.byType(SecurityHandoversScreen), findsOneWidget);
    expect(find.byType(SecurityHandoversSummaryCardWidget), findsOneWidget);
    expect(find.byType(SecurityHandoversListWidget), findsOneWidget);
    expect(find.textContaining('تسليمات'), findsOneWidget);
    expect(find.text('تسليم واحد لم يُقرأ بعد'), findsOneWidget);
    expect(find.text('غير مقروء'), findsOneWidget);

    await tester.tap(find.byType(AppRoundIconButton));
    await tester.pumpAndSettle();

    expect(find.byType(SecurityHomeScreen), findsOneWidget);

    final chipRow = find.byType(AppShortcutChipRow);
    expect(chipRow, findsOneWidget);
    await tester.drag(chipRow, const Offset(200, 0));
    await tester.pumpAndSettle();

    final reportFinder = find.text('التقرير');
    await tester.tap(reportFinder);
    await tester.pumpAndSettle();

    expect(find.byType(SecurityReportScreen), findsOneWidget);
    expect(find.byType(SecurityReportBody), findsOneWidget);
    expect(find.byType(AppBarChart), findsOneWidget);
    expect(find.text('الدخول حسب الساعة'), findsOneWidget);
    expect(find.textContaining('22'), findsOneWidget);
    expect(find.text('128'), findsOneWidget);
    expect(find.text('تنزيل التقرير'), findsOneWidget);
  });

  testWidgets('v15: AppChoiceList selects single item at a time',
      (tester) async {
    int? selected = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AppChoiceList(
          choices: const [
            AppChoiceData(icon: AppIcons.car, title: 'Item 1', line: 'Sub 1'),
            AppChoiceData(icon: AppIcons.film, title: 'Item 2', line: 'Sub 2'),
            AppChoiceData(icon: AppIcons.cctv, title: 'Item 3', line: 'Sub 3'),
          ],
          onChanged: (index) => selected = index,
        ),
      ),
    );

    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text('Item 2'), findsOneWidget);
    expect(find.text('Item 3'), findsOneWidget);

    final cards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(cards[0].isSelected, isTrue);
    expect(cards[1].isSelected, isFalse);
    expect(cards[2].isSelected, isFalse);

    await tester.tap(find.text('Item 2'));
    await tester.pump();

    expect(selected, 1);
    final updatedCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(updatedCards[0].isSelected, isFalse);
    expect(updatedCards[1].isSelected, isTrue);
    expect(updatedCards[2].isSelected, isFalse);
  });
}
