import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kmpndi_staff/app.dart';
import 'package:kmpndi_staff/core/localization/app_locales.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/router/app_router.dart';
import 'package:kmpndi_staff/core/widgets/app_amount_trailing.dart';
import 'package:kmpndi_staff/core/widgets/app_summary_card.dart';
import 'package:kmpndi_staff/features/finance/presentation/finance_routes.dart';
import 'package:kmpndi_staff/features/finance/presentation/screens/finance_home_screen.dart';
import 'package:kmpndi_staff/features/finance/presentation/screens/finance_invoice_screen.dart';
import 'package:kmpndi_staff/features/finance/presentation/screens/finance_invoices_screen.dart';
import 'package:kmpndi_staff/features/finance/presentation/screens/finance_issue_screen.dart';
import 'package:kmpndi_staff/features/finance/presentation/screens/finance_payments_screen.dart';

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
    initialAppRoute = FinanceRoutes.home;
  });

  testWidgets(
    'v33: finance — home, invoices, invoice, issue invoices (+ confirm), payments flow',
    (tester) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      rootNavigatorKey = GlobalKey<NavigatorState>();
      initialAppRoute = FinanceRoutes.home;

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

      expect(find.byType(FinanceHomeScreen), findsOneWidget);
      expect(find.text(LocaleKeys.rolesFinanceTitle.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.financeHomeCollection.tr()), findsOneWidget);
      expect(
          find.text(LocaleKeys.financeHomeOverdueUnits.tr()), findsOneWidget);
      expect(
          find.text(LocaleKeys.financeHomeNeedsDecision.tr()), findsOneWidget);
      expect(
          find.text(LocaleKeys.financeHomeIssueInvoices.tr()), findsOneWidget);

      await tester.tap(find.text(LocaleKeys.financeHomeIssueInvoices.tr()));
      await tester.pumpAndSettle();

      expect(find.byType(FinanceIssueScreen), findsOneWidget);
      expect(find.text(LocaleKeys.financeIssueMonthly.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.financeIssueMaintenanceFees.tr()),
          findsOneWidget);
      expect(find.text(LocaleKeys.financeIssueAllUnits.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.financeIssueToIssue.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.financeIssueTotal.tr()), findsOneWidget);

      final issueBtnFinder = find.text(
        LocaleKeys.financeIssueIssueCount.tr(namedArgs: {'count': '312'}),
      );
      expect(issueBtnFinder, findsOneWidget);
      await tester.tap(issueBtnFinder);
      await tester.pumpAndSettle();

      expect(
        find.text(LocaleKeys.financeIssueConfirmTitle
            .tr(namedArgs: {'count': '312'})),
        findsOneWidget,
      );
      expect(find.text(LocaleKeys.financeIssueConfirm.tr()), findsOneWidget);

      await tester.tap(find.text(LocaleKeys.financeIssueConfirm.tr()));
      await tester.pumpAndSettle();

      expect(find.byType(FinanceInvoicesScreen), findsOneWidget);
      expect(find.text(LocaleKeys.financeInvoicesTitle.tr()), findsWidgets);
      expect(find.text(LocaleKeys.financeInvoicesOverdue.tr()), findsOneWidget);
      expect(find.byType(AppAmountTrailing), findsWidgets);
      expect(find.text(LocaleKeys.financeSampleSameh.tr()), findsOneWidget);

      await tester.tap(find.text(LocaleKeys.financeSampleSameh.tr()));
      await tester.pumpAndSettle();

      expect(find.byType(FinanceInvoiceScreen), findsOneWidget);
      expect(find.byType(AppSummaryCard), findsOneWidget);
      expect(find.text(LocaleKeys.financeInvoiceUnit.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.financeSampleVilla18.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.financeInvoiceOwner.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.financeInvoiceNumber.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.financeInvoiceSendReminder.tr()),
          findsOneWidget);

      await tester.tap(find.text(LocaleKeys.financeInvoiceSendReminder.tr()));
      await tester.pumpAndSettle();

      expect(find.byType(FinanceInvoicesScreen), findsOneWidget);

      rootNavigatorKey.currentContext!.go(FinanceRoutes.payments);
      await tester.pumpAndSettle();

      expect(find.byType(FinancePaymentsScreen), findsOneWidget);
      expect(find.text(LocaleKeys.financePaymentsTitle.tr()), findsWidgets);
      expect(
          find.text(LocaleKeys.financePaymentsSubtitle.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.financeSampleOmar.tr()), findsOneWidget);
      expect(find.text(LocaleKeys.financeSampleMona.tr()), findsOneWidget);
    },
  );
}
