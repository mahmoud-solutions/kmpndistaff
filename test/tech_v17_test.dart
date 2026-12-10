import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:go_router/go_router.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/features/emergency/presentation/screens/emergency_log_screen.dart';
import 'package:kmpndi_staff/features/role_picker/presentation/screens/role_picker_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_schedule_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_task_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_tasks_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_working_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/widgets/tech_task/tech_task_start_sheet_widget.dart';
import 'package:kmpndi_staff/features/tech/presentation/widgets/tech_tasks/tech_tasks_availability_sheet_widget.dart';
import 'package:kmpndi_staff/features/tech/presentation/widgets/tech_working/tech_working_part_sheet_widget.dart';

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
    rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
    initialAppRoute = AppRoutes.splash;
  });

  testWidgets(
      'v18: technician full flow: my tasks -> task -> on the way -> start sheet -> working -> waiting part -> my tasks -> schedule',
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

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.byType(RolePickerScreen), findsOneWidget);
    await tester.tap(find.text('فني الصيانة'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الدخول ببصمة الوجه'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ابدأ الوردية'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTasksScreen), findsOneWidget);
    expect(find.text('صباح الخير، تامر'), findsOneWidget);
    expect(find.text('متاح'), findsOneWidget);
    expect(find.text('مهام اليوم'), findsOneWidget);
    expect(find.text('انتهت'), findsOneWidget);
    expect(find.text('المهمة الحالية'), findsOneWidget);
    expect(find.text('تسريب حوض المطبخ'), findsWidgets);
    expect(find.text('بقية اليوم'), findsOneWidget);

    await tester.tap(find.text('متاح'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTasksAvailabilitySheetWidget), findsOneWidget);
    expect(find.text('التوقف عن استلام المهام'), findsOneWidget);

    await tester.tap(find.text('مهمة خارج الكمبوند'));
    await tester.pumpAndSettle();

    final stopButton = find.descendant(
      of: find.byType(TechTasksAvailabilitySheetWidget),
      matching: find.byType(AppPrimaryButton),
    );
    expect(stopButton, findsOneWidget);
    await tester.tap(stopButton);
    await tester.pumpAndSettle();

    expect(find.byType(TechTasksAvailabilitySheetWidget), findsNothing);
    expect(find.byType(TechTasksScreen), findsOneWidget);

    await tester.tap(find.text('فتح المهمة'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTaskScreen), findsOneWidget);
    expect(find.text('المهمة'), findsOneWidget);
    expect(find.textContaining('SR-0188'), findsOneWidget);
    expect(find.text('عمر حسن'), findsOneWidget);
    expect(find.text('اتصال'), findsOneWidget);
    expect(find.text('صورتان من الساكن'), findsOneWidget);
    expect(find.text('أنا في الطريق'), findsOneWidget);

    await tester.tap(find.text('أنا في الطريق'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTaskScreen), findsOneWidget);
    expect(find.text('وصلت إلى المكان'), findsOneWidget);

    await tester.tap(find.text('وصلت إلى المكان'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTaskStartSheetWidget), findsOneWidget);
    expect(find.text('كيف دخلت؟'), findsOneWidget);
    expect(find.text('فتح الساكن الباب'), findsOneWidget);
    expect(find.text('المفتاح من الأمن'), findsOneWidget);
    expect(find.text('إضافة صورة قبل البدء، اختيارية'), findsOneWidget);
    expect(find.text('بدء العمل'), findsOneWidget);
    expect(find.text('الساكن غير موجود'), findsOneWidget);

    await tester.tap(find.text('بدء العمل'));
    await tester.pumpAndSettle();

    expect(find.byType(TechWorkingScreen), findsOneWidget);
    expect(find.textContaining('قيد العمل منذ'), findsOneWidget);
    expect(find.text('تسريب حوض المطبخ'), findsOneWidget);
    expect(find.text('بانتظار قطعة'), findsOneWidget);
    expect(find.text('إنهاء المهمة'), findsOneWidget);

    await tester.tap(find.text('بانتظار قطعة'));
    await tester.pumpAndSettle();

    expect(find.byType(TechWorkingPartSheetWidget), findsOneWidget);
    expect(
        find.text('تبقى المهمة مفتوحة باسمك حتى تصل القطعة'), findsOneWidget);
    expect(find.text('محبس زاوية للحوض'), findsOneWidget);
    expect(find.text('من سيُحضرها؟'), findsOneWidget);
    expect(find.text('الساكن يُحضرها'), findsOneWidget);
    expect(find.text('سأُحضرها بنفسي'), findsOneWidget);
    expect(find.text('إيقاف المهمة مؤقتًا'), findsOneWidget);

    await tester.tap(find.text('إيقاف المهمة مؤقتًا'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTasksScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('الجدول'));
    await tester.pumpAndSettle();

    expect(find.byType(TechScheduleScreen), findsOneWidget);
    expect(find.text('الجدول'), findsNWidgets(2));
    expect(find.textContaining('ورديتك اليوم'), findsOneWidget);
    expect(find.text('اليوم'), findsOneWidget);
    expect(find.text('غدًا'), findsOneWidget);
    expect(find.text('السبت'), findsOneWidget);
    expect(find.text('فحص ضغط المياه'), findsOneWidget);

    await tester.tap(find.text('تسريب حوض المطبخ'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTaskScreen), findsOneWidget);

    rootNavigatorKey.currentContext?.go('/emergency/log');
    await tester.pumpAndSettle();

    expect(find.byType(EmergencyLogScreen), findsOneWidget);
    expect(find.text('السجل'), findsWidgets);
    expect(find.text('الحالات المنتهية ونتيجتها'), findsOneWidget);
    expect(find.text('حالة طبية في فيلا 12'), findsOneWidget);
    expect(find.text('استغاثة من شقة 8أ'), findsOneWidget);
  });
}
