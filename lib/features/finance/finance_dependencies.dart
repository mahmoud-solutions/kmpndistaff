import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import 'data/datasources/finance_remote_data_source.dart';
import 'data/datasources/finance_remote_data_source_impl.dart';
import 'data/repositories/finance_repository_impl.dart';
import 'domain/repositories/finance_repository.dart';
import 'domain/usecases/get_finance_home.dart';
import 'domain/usecases/get_finance_rows.dart';
import 'domain/usecases/get_refund_detail.dart';
import 'domain/usecases/accept_refund_exception.dart';
import 'domain/usecases/reject_refund_exception.dart';
import 'domain/usecases/get_finance_disputes.dart';
import 'domain/usecases/get_finance_dispute_detail.dart';
import 'domain/usecases/open_finance_dispute.dart';
import 'domain/usecases/decide_finance_dispute.dart';
import 'domain/usecases/get_finance_overdue_units.dart';
import 'domain/usecases/get_finance_reports.dart';
import 'domain/usecases/preview_finance_invoice_run.dart';
import 'domain/usecases/issue_finance_invoice_run.dart';
import 'domain/usecases/get_finance_registration_review.dart';
import 'domain/usecases/confirm_finance_registration.dart';
import 'domain/usecases/hold_finance_registration.dart';
import 'domain/usecases/get_finance_bill_detail_use_case.dart'; //
import 'domain/usecases/post_finance_bill_reminder_use_case.dart'; //
import 'domain/usecases/get_finance_payment_detail_use_case.dart'; //
import 'domain/usecases/get_finance_registrations_use_case.dart'; //
import 'domain/usecases/get_finance_unit_targets_use_case.dart'; //

/// Everything the Finance feature needs, created on first use.
void registerFinanceFeature() {
  serviceLocator
    ..registerLazySingleton<FinanceRemoteDataSource>(
      () => FinanceRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<FinanceRepository>(
      () => FinanceRepositoryImpl(serviceLocator<FinanceRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetFinanceHome(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetFinanceRows(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetRefundDetail(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => AcceptRefundException(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => RejectRefundException(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetFinanceDisputes(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetFinanceDisputeDetail(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => OpenFinanceDispute(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => DecideFinanceDispute(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetFinanceOverdueUnits(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetFinanceReports(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => PreviewFinanceInvoiceRun(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => IssueFinanceInvoiceRun(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => GetFinanceRegistrationReview(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => ConfirmFinanceRegistration(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(
        () => HoldFinanceRegistration(serviceLocator<FinanceRepository>()))
    ..registerLazySingleton(() => //
        GetFinanceBillDetailUseCase(serviceLocator<FinanceRepository>())) //
    ..registerLazySingleton(() => //
        PostFinanceBillReminderUseCase(serviceLocator<FinanceRepository>())) //
    ..registerLazySingleton(() => //
        GetFinancePaymentDetailUseCase(serviceLocator<FinanceRepository>())) //
    ..registerLazySingleton(() => //
        GetFinanceRegistrationsUseCase(serviceLocator<FinanceRepository>())) //
    ..registerLazySingleton(() => //
        GetFinanceUnitTargetsUseCase(serviceLocator<FinanceRepository>())); //
}
