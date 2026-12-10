import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/widgets/app_selection_card.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/features/tech/domain/entities/tech_task_stage.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_tasks_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/screens/tech_working_screen.dart';
import 'package:kmpndi_staff/features/tech/presentation/widgets/tech_task/tech_task_start_sheet_widget.dart';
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
    rootNavigatorKey = GlobalKey();
    initialAppRoute = AppRoutes.splash;
  });

  testWidgets('TechTaskStage query parsing', (tester) async {
    expect(TechTaskStage.fromQuery(null), TechTaskStage.assigned);
    expect(TechTaskStage.fromQuery('assigned'), TechTaskStage.assigned);
    expect(TechTaskStage.fromQuery('on-the-way'), TechTaskStage.onTheWay);
    expect(TechTaskStage.fromQuery('unknown'), TechTaskStage.assigned);
  });

  testWidgets(
      'v18: technician start sheet, working screen, part sheet, and back navigation flow',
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('فني الصيانة'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الدخول ببصمة الوجه'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ابدأ الوردية'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('فتح المهمة'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('أنا في الطريق'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('وصلت إلى المكان'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTaskStartSheetWidget), findsOneWidget);
    expect(find.text('كيف دخلت؟'), findsOneWidget);
    expect(find.text('فيلا 27، المطبخ'), findsWidgets);

    final startCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(startCards[0].isSelected, isTrue);
    expect(startCards[1].isSelected, isFalse);

    await tester.tap(find.text('المفتاح من الأمن'));
    await tester.pumpAndSettle();

    final updatedStartCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(updatedStartCards[0].isSelected, isFalse);
    expect(updatedStartCards[1].isSelected, isTrue);

    await tester.tap(find.text('بدء العمل'));
    await tester.pumpAndSettle();

    expect(find.byType(TechWorkingScreen), findsOneWidget);

    await tester.tap(find.text('بانتظار قطعة'));
    await tester.pumpAndSettle();

    expect(find.byType(TechWorkingPartSheetWidget), findsOneWidget);

    final textField = tester.widget<AppTextField>(find.byType(AppTextField));
    expect(textField.initialValue, 'محبس زاوية للحوض');
    expect(find.text('محبس زاوية للحوض'), findsOneWidget);

    final partCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(partCards[0].isSelected, isTrue);
    expect(partCards[1].isSelected, isFalse);

    await tester.tap(find.text('سأُحضرها بنفسي'));
    await tester.pumpAndSettle();

    final updatedPartCards = tester
        .widgetList<AppSelectionCard>(find.byType(AppSelectionCard))
        .toList();
    expect(updatedPartCards[0].isSelected, isFalse);
    expect(updatedPartCards[1].isSelected, isTrue);

    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(find.byType(TechWorkingScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('رجوع'));
    await tester.pumpAndSettle();

    expect(find.byType(TechTasksScreen), findsOneWidget);
  });
}
