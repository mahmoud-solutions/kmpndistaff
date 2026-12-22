import '../../core/di/service_locator.dart';
import '../../core/network/rpc_client.dart';
import 'data/datasources/residents_remote_data_source.dart';
import 'data/datasources/residents_remote_data_source_impl.dart';
import 'data/repositories/residents_repository_impl.dart';
import 'domain/usecases/get_resident_documents_use_case.dart'; //
import 'domain/usecases/get_unit_active_suspension_use_case.dart'; //
import 'domain/repositories/residents_repository.dart';
import 'domain/usecases/get_residents_inbox.dart';
import 'domain/usecases/get_registration_review.dart';
import 'domain/usecases/approve_registration.dart';
import 'domain/usecases/reject_registration.dart';
import 'domain/usecases/request_registration_info.dart';
import 'domain/usecases/approve_tenant_request.dart';
import 'domain/usecases/ask_owner_for_lease.dart';
import 'domain/usecases/decide_listing.dart';
import 'domain/usecases/get_complaints.dart';
import 'domain/usecases/get_complaint_messages.dart';
import 'domain/usecases/post_complaint_message.dart';
import 'domain/usecases/close_complaint.dart';
import 'domain/usecases/get_units.dart';
import 'domain/usecases/get_visitor_rules.dart';
import 'domain/usecases/get_resident_profile.dart';
import 'domain/usecases/search_compound_residents.dart';
import 'domain/usecases/get_unit_household.dart';
import 'domain/usecases/set_member_permissions.dart';
import 'domain/usecases/get_resident_cards.dart';
import 'domain/usecases/block_resident_credential.dart';
import 'domain/usecases/issue_resident_credential.dart';
import 'domain/usecases/restrict_unit_services.dart';
import 'domain/usecases/lift_service_restriction.dart';
import 'domain/usecases/suspend_unit.dart';
import 'domain/usecases/lift_unit_suspension.dart';
import 'domain/usecases/preview_visitor_rules_impact.dart';
import 'domain/usecases/save_visitor_rules.dart';
import 'domain/usecases/end_unit_lease.dart';
import 'domain/usecases/decide_household_member.dart';

/// Everything the Residents feature needs, created on first use.
void registerResidentsFeature() {
  serviceLocator
    ..registerLazySingleton<ResidentsRemoteDataSource>(
      () => ResidentsRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<ResidentsRepository>(
      () =>
          ResidentsRepositoryImpl(serviceLocator<ResidentsRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetResidentsInbox(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetRegistrationReview(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => ApproveRegistration(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => RejectRegistration(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => RequestRegistrationInfo(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => ApproveTenantRequest(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => AskOwnerForLease(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => DecideListing(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetComplaints(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetComplaintMessages(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => PostComplaintMessage(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => CloseComplaint(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetUnits(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetVisitorRules(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetResidentProfile(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => SearchCompoundResidents(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetUnitHousehold(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => SetMemberPermissions(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => GetResidentCards(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => BlockResidentCredential(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => IssueResidentCredential(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => RestrictUnitServices(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => LiftServiceRestriction(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => SuspendUnit(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => LiftUnitSuspension(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => PreviewVisitorRulesImpact(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => SaveVisitorRules(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => EndUnitLease(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton(
        () => DecideHouseholdMember(serviceLocator<ResidentsRepository>()))
    ..registerLazySingleton( //
        () => GetResidentDocumentsUseCase(serviceLocator<ResidentsRepository>())) //
    ..registerLazySingleton(() => //
        GetUnitActiveSuspensionUseCase(serviceLocator<ResidentsRepository>())); //
}
