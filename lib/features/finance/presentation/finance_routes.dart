import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_env.dart';
import '../domain/entities/finance_backend_entities.dart';
import 'screens/staff_finance_more_screens.dart';
import 'screens/staff_finance_screens.dart';

import 'screens/finance_dispute_screen.dart';
import 'screens/finance_disputes_screen.dart';
import 'screens/finance_home_screen.dart';
import 'screens/finance_invoice_screen.dart';
import 'screens/finance_invoices_screen.dart';
import 'screens/finance_issue_screen.dart';
import 'screens/finance_more_screen.dart';
import 'screens/finance_overdue_screen.dart';
import 'screens/finance_payment_screen.dart';
import 'screens/finance_payments_screen.dart';
import 'screens/finance_refund_screen.dart';
import 'screens/staff_finance_refund_screen.dart';
import 'screens/finance_refunds_screen.dart';
import 'screens/finance_registration_screen.dart';
import 'screens/finance_reports_screen.dart';
import '../../gate/presentation/screens/staff_gate_notifications_screen.dart'; //
import 'screens/finance_bill/finance_bill_page.dart'; //
import 'screens/finance_dispute/finance_dispute_page.dart'; //
import 'screens/finance_issue/finance_issue_page.dart'; //
import 'screens/finance_payment/finance_payment_page.dart'; //
import 'screens/finance_registrations/finance_registrations_page.dart'; //

abstract final class FinanceRoutes {
  static const String home = '/finance/home';
  static const String invoices = '/finance/invoices';
  static const String payments = '/finance/payments';
  static const String issueSegment = 'issue';
  static const String issue = '$home/$issueSegment';
  static const String idParam = 'id';
  static const String invoiceSegment = 'invoice/:$idParam';
  static const String refunds = '/finance/refunds';
  static const String paymentSegment = 'payment/:$idParam';
  static const String refundSegment = 'refund/:$idParam';
  static const String more = '/finance/more';
  static const String disputesSegment = 'disputes';
  static const String disputes = '$more/$disputesSegment';
  static const String disputeSegment = 'dispute/:$idParam';
  static const String overdueSegment = 'overdue';
  static const String overdue = '$more/$overdueSegment';
  static const String reportsSegment = 'reports';
  static const String reports = '$more/$reportsSegment';
  static const String registrationSegment = 'registration/:$idParam';
  static const String registrationsSegment = 'registrations'; //
  static const String registrations = '$home/$registrationsSegment'; //
  static const String notificationsSegment = 'notifications'; //
  static const String notifications = '$home/$notificationsSegment'; //

  static String invoice(String id) => '$invoices/invoice/$id';

  static String payment(String id) => '$payments/payment/$id';

  static String refund(String id) => '$refunds/refund/$id';

  static String homeRefund(String id) => '$home/refund/$id';

  static String dispute(String id) => '$disputes/dispute/$id';

  static String homeDispute(String id) => '$home/dispute/$id';

  static String registration(String id) => '$home/registration/$id';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffFinanceHomeScreen()
            : const FinanceHomeScreen();
      case 'invoices':
        return AppEnv.hasBackend
            ? const StaffFinanceListScreen(kind: FinanceListKind.invoices)
            : const FinanceInvoicesScreen();
      case 'payments':
        return AppEnv.hasBackend
            ? const StaffFinanceListScreen(kind: FinanceListKind.payments)
            : const FinancePaymentsScreen();
      case 'refunds':
        return AppEnv.hasBackend
            ? const StaffFinanceListScreen(kind: FinanceListKind.refunds)
            : const FinanceRefundsScreen();
      case 'more':
        return const FinanceMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'home' => [
          GoRoute(
            path: issueSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const FinanceIssuePage() //
                : const FinanceIssueScreen(),
          ),
          GoRoute( //
            path: registrationsSegment, //
            parentNavigatorKey: rootNavigatorKey, //
            builder: (context, state) => const FinanceRegistrationsPage(), //
          ), //
          GoRoute( //
            path: notificationsSegment, //
            parentNavigatorKey: rootNavigatorKey, //
            builder: (context, state) => const StaffGateNotificationsScreen(), //
          ), //
          _refundRoute(rootNavigatorKey),
          _disputeRoute(rootNavigatorKey),
          GoRoute(
            path: registrationSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffFinanceRegistrationScreen(registrationId: _id(state))
                : FinanceRegistrationScreen(registrationId: _id(state)),
          ),
        ],
      'invoices' => [
          GoRoute(
            path: invoiceSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend //
                ? FinanceBillPage(billId: _id(state)) //
                : FinanceInvoiceScreen(invoiceId: _id(state)), //
          ),
        ],
      'payments' => [
          GoRoute(
            path: paymentSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend //
                ? FinancePaymentPage(paymentId: _id(state)) //
                : FinancePaymentScreen(paymentId: _id(state)), //
          ),
        ],
      'refunds' => [_refundRoute(rootNavigatorKey)],
      'more' => [
          GoRoute(
            path: disputesSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffFinanceDisputesScreen()
                : const FinanceDisputesScreen(),
            routes: [_disputeRoute(rootNavigatorKey)],
          ),
          GoRoute(
            path: overdueSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffFinanceOverdueScreen()
                : const FinanceOverdueScreen(),
          ),
          GoRoute(
            path: reportsSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffFinanceReportsScreen()
                : const FinanceReportsScreen(),
          ),
        ],
      _ => const [],
    };
  }

  static String _id(GoRouterState state) => state.pathParameters[idParam] ?? '';

  static GoRoute _refundRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: refundSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? StaffFinanceRefundScreen(refundId: _id(state))
            : FinanceRefundScreen(refundId: _id(state)),
      );

  static GoRoute _disputeRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: disputeSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? FinanceDisputePage(disputeId: _id(state)) //
            : FinanceDisputeScreen(disputeId: _id(state)),
      );
}
