import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/widgets/app_note_field.dart';
import 'package:kmpndi_staff/features/emergency/presentation/screens/emergency_active_screen.dart';
import 'package:kmpndi_staff/features/emergency/presentation/screens/emergency_cases_screen.dart';
import 'package:kmpndi_staff/features/emergency/presentation/screens/emergency_declare_screen.dart';
import 'package:kmpndi_staff/features/emergency/presentation/screens/emergency_home_screen.dart';
import 'package:kmpndi_staff/features/emergency/presentation/screens/emergency_sos_screen.dart';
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

  testWidgets(
      'v16: emergency officer home, sos, declare, confirm, active, cases flow',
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
    await tester.tap(find.text('مسؤول الطوارئ'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الدخول ببصمة الوجه'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ابدأ الوردية'));
    await tester.pumpAndSettle();

    expect(find.byType(EmergencyHomeScreen), findsOneWidget);
    expect(find.text('حالة مفتوحة'), findsOneWidget);
    expect(find.text('حالة أمس'), findsOneWidget);
    expect(find.text('استغاثة طبية من فيلا 27'), findsOneWidget);

    await tester.tap(find.text('فتح الحالة'));
    await tester.pumpAndSettle();

    expect(find.byType(EmergencySosScreen), findsOneWidget);
    expect(find.text('استغاثة من فيلا 27'), findsOneWidget);
    expect(find.text('طلب فتح البوابة للإسعاف'), findsOneWidget);

    await tester.tap(find.text('أنا في الطريق'));
    await tester.pumpAndSettle();

    expect(find.byType(EmergencyHomeScreen), findsOneWidget);

    await tester.tap(find.text('إعلان حالة طوارئ'));
    await tester.pumpAndSettle();

    expect(find.byType(EmergencyDeclareScreen), findsOneWidget);
    expect(find.text('نوع الحالة'), findsOneWidget);
    expect(find.text('حريق'), findsOneWidget);
    expect(find.text('مبنى 5'), findsOneWidget);

    await tester.tap(find.text('إعلان حالة الطوارئ'));
    await tester.pumpAndSettle();

    expect(find.text('إعلان حالة الطوارئ؟'), findsOneWidget);
    expect(find.text('إلغاء'), findsOneWidget);
    expect(find.text('تأكيد الإعلان'), findsOneWidget);

    await tester.tap(find.text('تأكيد الإعلان'));
    await tester.pumpAndSettle();

    expect(find.byType(EmergencyActiveScreen), findsOneWidget);
    expect(find.text('حريق في مبنى 5'), findsOneWidget);
    expect(find.text('الكمبوند في حالة إغلاق'), findsOneWidget);
    expect(find.text('إنهاء حالة الطوارئ'), findsOneWidget);

    await tester.tap(find.text('إنهاء حالة الطوارئ'));
    await tester.pumpAndSettle();

    expect(find.byType(EmergencyHomeScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('الحالات'));
    await tester.pumpAndSettle();

    expect(find.byType(EmergencyCasesScreen), findsOneWidget);
    expect(find.text('استغاثة من فيلا 27'), findsOneWidget);
    expect(find.text('حريق في مبنى 5'), findsOneWidget);

    await tester.tap(find.text('استغاثة من فيلا 27'));
    await tester.pumpAndSettle();
    expect(find.byType(EmergencySosScreen), findsOneWidget);

    await tester.tap(find.text('أنا في الطريق'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('الحالات'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('حريق في مبنى 5'));
    await tester.pumpAndSettle();
    expect(find.byType(EmergencyActiveScreen), findsOneWidget);

    await tester.tap(find.text('إنهاء حالة الطوارئ'));
    await tester.pumpAndSettle();
    expect(find.byType(EmergencyHomeScreen), findsOneWidget);
  });

  testWidgets('v16: AppNoteField retains and updates initialValue correctly',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppNoteField(
            label: 'ملاحظة',
            initialValue: 'نص تجريبي أولي',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.controller?.text, 'نص تجريبي أولي');
    await tester.enterText(find.byType(TextField), 'نص معدل جديد');
    await tester.pumpAndSettle();
    expect(textField.controller?.text, 'نص معدل جديد');
  });
}
