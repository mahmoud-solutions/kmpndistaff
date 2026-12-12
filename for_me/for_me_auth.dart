import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/errors/failures.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/network/edge_function_client.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/roles/staff_role.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_countdown_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_otp_field.dart';
import 'package:kmpndi_staff/core/widgets/app_phone_field.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_checkbox_row.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_text_link.dart';

/// Everything the Auth feature needs, created on first use.
void registerAuthFeature() {
  serviceLocator
    // data
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(
        serviceLocator<EdgeFunctionClient>(),
        serviceLocator<SupabaseClient>(),
      ),
    )
    ..registerLazySingleton<StaffAccessRemoteDataSource>(
      () => StaffAccessRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(serviceLocator<AuthRemoteDataSource>()),
    )
    ..registerLazySingleton<StaffAccessRepository>(
      () => StaffAccessRepositoryImpl(
        serviceLocator<StaffAccessRemoteDataSource>(),
      ),
    )
    // domain
    ..registerLazySingleton(
      () => SendStaffSignInCode(serviceLocator<AuthRepository>()),
    )
    ..registerLazySingleton(
      () => VerifyStaffSignInCode(serviceLocator<AuthRepository>()),
    )
    ..registerLazySingleton(
      () => SignOutStaff(serviceLocator<AuthRepository>()),
    )
    ..registerLazySingleton(
      () => LoadMyStaffAccess(serviceLocator<StaffAccessRepository>()),
    )
    ..registerLazySingleton(
      () => GetMyCapabilities(serviceLocator<StaffAccessRepository>()),
    )
    // presentation: one cubit per screen, one session for the whole app
    ..registerFactory(
      () => PhoneSignInCubit(serviceLocator<SendStaffSignInCode>()),
    )
    ..registerFactory(
      () => OtpVerificationCubit(
        serviceLocator<VerifyStaffSignInCode>(),
        serviceLocator<SendStaffSignInCode>(),
      ),
    )
    ..registerLazySingleton(
      () => StaffSessionCubit(
        serviceLocator<LoadMyStaffAccess>(),
        serviceLocator<GetMyCapabilities>(),
        serviceLocator<SignOutStaff>(),
      ),
    );
}

/// The answer to "send me a sign-in code" (`auth-otp/send`).
class OtpRequestEntity extends Equatable {
  const OtpRequestEntity({required this.resendAfterSeconds});

  /// How long to wait before "Resend code" is allowed.
  final int resendAfterSeconds;

  @override
  List<Object?> get props => [resendAfterSeconds];
}

/// What the signed-in staff member may open: the compound, the roles and
/// the permission codes (`my_capabilities`).
class StaffAccessEntity extends Equatable {
  const StaffAccessEntity({
    required this.compoundId,
    required this.roles,
    required this.capabilities,
    this.nameArabic,
    this.nameEnglish,
  });

  final int compoundId;
  final List<StaffRole> roles;

  /// Permission codes such as `gate.scan` or `finance.manage`.
  final Set<String> capabilities;

  /// The staff member's full name (`my_account`), for the greetings.
  final String? nameArabic;
  final String? nameEnglish;

  /// The name in [languageCode], else the other one.
  String? nameIn(String languageCode) => languageCode == 'ar'
      ? nameArabic ?? nameEnglish
      : nameEnglish ?? nameArabic;

  bool hasCapability(String code) => capabilities.contains(code);

  StaffAccessEntity copyWithCapabilities(Set<String> newCapabilities) =>
      StaffAccessEntity(
        compoundId: compoundId,
        roles: roles,
        capabilities: newCapabilities,
        nameArabic: nameArabic,
        nameEnglish: nameEnglish,
      );

  @override
  List<Object?> get props =>
      [compoundId, roles, capabilities, nameArabic, nameEnglish];
}

/// One row of `my_staff_compounds()`: where the person is staff, with
/// which roles.
class StaffMembershipEntity extends Equatable {
  const StaffMembershipEntity({
    required this.compoundId,
    required this.roles,
    required this.status,
  });

  final int compoundId;

  /// Roles the app knows, in the server's order; unknown keys are dropped.
  final List<StaffRole> roles;
  final StaffMembershipStatus status;

  @override
  List<Object?> get props => [compoundId, roles, status];
}

/// The staff account's state in one compound (`my_staff_compounds.status`).
enum StaffMembershipStatus {
  /// Added by the admin, not yet activated by the staff member.
  invited,
  active,
  suspended,
  removed;

  static StaffMembershipStatus fromCode(String? code) =>
      StaffMembershipStatus.values.firstWhere(
        (status) => status.name == code,
        orElse: () => StaffMembershipStatus.removed,
      );

  bool get canUseTheApp => this == invited || this == active;
}

abstract interface class AuthRepository {
  /// `auth-otp/send` with `app: staff`. Fails with `not_registered` when the
  /// admin has not added this number as staff.
  ResultFuture<OtpRequestEntity> sendStaffSignInCodeToPhone(String phone);

  /// `auth-otp/verify`, then hands the session to Supabase.
  ResultVoid verifySignInCodeAndStartSession({
    required String phone,
    required String code,
  });

  /// True when a signed-in session was restored at start-up.
  bool get hasSavedSession;

  /// Emits whenever the person signs in or out (the router listens).
  Stream<void> watchSessionChanges();

  ResultVoid signOutCurrentStaff();
}

abstract interface class StaffAccessRepository {
  /// `my_staff_compounds()` — empty when the person is not staff anywhere.
  ResultFuture<List<StaffMembershipEntity>> getMyStaffMemberships();

  /// `activate_my_staff_account` — first sign-in of an invited account.
  ResultFuture<StaffMembershipStatus> activateMyStaffAccount(int compoundId);

  /// `my_capabilities` — the permission codes held in the compound.
  ResultFuture<Set<String>> getMyCapabilities(int compoundId);

  /// `my_account` — the full name in Arabic and English (either may be
  /// null).
  ResultFuture<({String? arabic, String? english})> getMyName();
}

/// [call] takes the compound id. Refreshed when the app comes back to the
/// foreground, since an admin's change applies at once.
class GetMyCapabilities extends UseCase<Set<String>, int> {
  const GetMyCapabilities(this._repository);

  final StaffAccessRepository _repository;

  @override
  ResultFuture<Set<String>> call(int params) =>
      _repository.getMyCapabilities(params);
}

/// Right after sign-in (or at start-up with a saved session): which compound
/// and roles this staff member has, activating an invited account first.
///
/// Fails with `not_staff` when the person is not staff anywhere, and with
/// `account_suspended` when every staff account is suspended or removed.
class LoadMyStaffAccess extends UseCase<StaffAccessEntity, NoParams> {
  const LoadMyStaffAccess(this._repository);

  final StaffAccessRepository _repository;

  @override
  ResultFuture<StaffAccessEntity> call(NoParams params) async {
    final membershipsResult = await _repository.getMyStaffMemberships();
    final membershipsFailure = membershipsResult.getLeft().toNullable();
    if (membershipsFailure != null) return Left(membershipsFailure);
    final memberships = membershipsResult.getOrElse((_) => const []);

    final membership = _pickUsableMembership(memberships);
    if (membership == null) {
      return Left(_whyTheAppCannotBeUsed(memberships));
    }

    if (membership.status == StaffMembershipStatus.invited) {
      final activation =
          await _repository.activateMyStaffAccount(membership.compoundId);
      final activationFailure = activation.getLeft().toNullable();
      if (activationFailure != null) return Left(activationFailure);
    }

    final capabilitiesResult =
        await _repository.getMyCapabilities(membership.compoundId);
    final capabilitiesFailure = capabilitiesResult.getLeft().toNullable();
    if (capabilitiesFailure != null) return Left(capabilitiesFailure);

    // The name is only for the greetings: without it the app still works.
    final name = (await _repository.getMyName()).toNullable();
    return Right(StaffAccessEntity(
      compoundId: membership.compoundId,
      roles: membership.roles,
      capabilities: capabilitiesResult.getOrElse((_) => const {}),
      nameArabic: name?.arabic,
      nameEnglish: name?.english,
    ));
  }

  /// The first active account with roles, else the first invited one.
  static StaffMembershipEntity? _pickUsableMembership(
    List<StaffMembershipEntity> memberships,
  ) {
    final usable = [
      for (final membership in memberships)
        if (membership.status.canUseTheApp && membership.roles.isNotEmpty)
          membership,
    ];
    if (usable.isEmpty) return null;
    return usable.firstWhere(
      (membership) => membership.status == StaffMembershipStatus.active,
      orElse: () => usable.first,
    );
  }

  static Failure _whyTheAppCannotBeUsed(
    List<StaffMembershipEntity> memberships,
  ) {
    final isSuspended = memberships.any(
      (membership) => !membership.status.canUseTheApp,
    );
    return ForbiddenFailure(
      code: isSuspended ? 'account_suspended' : 'not_staff',
    );
  }
}

/// [call] takes the phone, already normalised to `201xxxxxxxxx`.
class SendStaffSignInCode extends UseCase<OtpRequestEntity, String> {
  const SendStaffSignInCode(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<OtpRequestEntity> call(String params) =>
      _repository.sendStaffSignInCodeToPhone(params);
}

class SignOutStaff extends UseCase<void, NoParams> {
  const SignOutStaff(this._repository);

  final AuthRepository _repository;

  @override
  ResultVoid call(NoParams params) => _repository.signOutCurrentStaff();
}

class VerifyStaffSignInCode extends UseCase<void, VerifyStaffSignInCodeParams> {
  const VerifyStaffSignInCode(this._repository);

  final AuthRepository _repository;

  @override
  ResultVoid call(VerifyStaffSignInCodeParams params) =>
      _repository.verifySignInCodeAndStartSession(
        phone: params.phone,
        code: params.code,
      );
}

class VerifyStaffSignInCodeParams extends Equatable {
  const VerifyStaffSignInCodeParams({required this.phone, required this.code});

  final String phone;
  final String code;

  @override
  List<Object?> get props => [phone, code];
}

/// `auth-otp/send` data: `{"sent": true, "resend_after_seconds": 60}`.
abstract final class OtpRequestModel {
  static const _defaultResendAfterSeconds = 60;

  static OtpRequestEntity fromJson(DataMap json) => OtpRequestEntity(
        resendAfterSeconds: json.readIntOrNull('resend_after_seconds') ??
            _defaultResendAfterSeconds,
      );
}

/// Row of `my_staff_compounds()`:
/// `(compound_id smallint, roles text[], status text)`.
abstract final class StaffMembershipModel {
  static StaffMembershipEntity fromJson(DataMap json) => StaffMembershipEntity(
        compoundId: json.readIntOrNull('compound_id') ?? 0,
        roles: [
          for (final key in json.readListOfStrings('roles'))
            if (_roleForKeyOrNull(key) case final role?) role,
        ],
        status: StaffMembershipStatus.fromCode(json.readStringOrNull('status')),
      );

  /// The server's role keys are the StaffRole paths; unknown keys → null.
  static StaffRole? _roleForKeyOrNull(String key) {
    for (final role in StaffRole.values) {
      if (role.path == key) return role;
    }
    return null;
  }
}

abstract interface class AuthRemoteDataSource {
  Future<OtpRequestEntity> sendStaffSignInCodeToPhone(String phone);

  Future<void> verifySignInCodeAndStartSession({
    required String phone,
    required String code,
  });

  bool get hasSavedSession;

  Stream<void> watchSessionChanges();

  Future<void> signOutCurrentStaff();
}

/// Sign-in always goes through the `auth-otp` Edge Function (never
/// `signInWithOtp` directly): it enforces the send limit, the resend wait,
/// the wrong-code lock and who may use the staff app.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._functions, this._client);

  final EdgeFunctionClient _functions;
  final SupabaseClient _client;

  @override
  Future<OtpRequestEntity> sendStaffSignInCodeToPhone(String phone) async {
    final data = await _functions.invokeEdgeFunctionReturningObject(
      'auth-otp/send',
      body: {'phone': phone, 'app': 'staff'},
    );
    return OtpRequestModel.fromJson(data);
  }

  @override
  Future<void> verifySignInCodeAndStartSession({
    required String phone,
    required String code,
  }) async {
    final data = await _functions.invokeEdgeFunctionReturningObject(
      'auth-otp/verify',
      body: {'phone': phone, 'code': code},
    );
    final refreshToken = data.readStringOrNull('refresh_token');
    if (refreshToken == null) {
      throw const FormatException('auth-otp/verify: no refresh_token');
    }
    // From here supabase_flutter keeps and refreshes the session by itself.
    await _client.auth.setSession(refreshToken);
  }

  @override
  bool get hasSavedSession => _client.auth.currentSession != null;

  @override
  Stream<void> watchSessionChanges() => _client.auth.onAuthStateChange
      .where((state) => state.event == AuthChangeEvent.signedOut)
      .map((_) {});

  @override
  Future<void> signOutCurrentStaff() => _client.auth.signOut();
}

abstract interface class StaffAccessRemoteDataSource {
  Future<List<StaffMembershipEntity>> fetchMyStaffMemberships();

  Future<StaffMembershipStatus> activateMyStaffAccount(int compoundId);

  Future<Set<String>> fetchMyCapabilities(int compoundId);

  Future<({String? arabic, String? english})> fetchMyName();
}

class StaffAccessRemoteDataSourceImpl implements StaffAccessRemoteDataSource {
  StaffAccessRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  @override
  Future<List<StaffMembershipEntity>> fetchMyStaffMemberships() async {
    final rows = await _rpc.callRpcFunctionReturningList('my_staff_compounds');
    return rows.map(StaffMembershipModel.fromJson).toList(growable: false);
  }

  @override
  Future<StaffMembershipStatus> activateMyStaffAccount(int compoundId) async {
    final row = await _rpc.callRpcFunctionReturningObject(
      'activate_my_staff_account',
      {'p_compound_id': compoundId},
    );
    return StaffMembershipStatus.fromCode(row?.readStringOrNull('status'));
  }

  @override
  Future<Set<String>> fetchMyCapabilities(int compoundId) async {
    final codes = await _rpc.callRpcFunction(
      'my_capabilities',
      {'p_compound_id': compoundId},
    );
    if (codes is! List) return const {};
    return {
      for (final code in codes)
        if (code != null) code.toString()
    };
  }

  /// `my_account`: {profile_id, full_name_a, full_name_e, first_name_a, …}.
  @override
  Future<({String? arabic, String? english})> fetchMyName() async {
    final account = await _rpc.callRpcFunctionReturningObject('my_account');
    return (
      arabic: account?.readStringOrNull('full_name_a'),
      english: account?.readStringOrNull('full_name_e'),
    );
  }
}

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  ResultFuture<OtpRequestEntity> sendStaffSignInCodeToPhone(String phone) =>
      runAndCatchFailure(() => _remote.sendStaffSignInCodeToPhone(phone));

  @override
  ResultVoid verifySignInCodeAndStartSession({
    required String phone,
    required String code,
  }) =>
      runAndCatchFailure(
        () => _remote.verifySignInCodeAndStartSession(phone: phone, code: code),
      );

  @override
  bool get hasSavedSession => _remote.hasSavedSession;

  @override
  Stream<void> watchSessionChanges() => _remote.watchSessionChanges();

  @override
  ResultVoid signOutCurrentStaff() =>
      runAndCatchFailure(_remote.signOutCurrentStaff);
}

class StaffAccessRepositoryImpl implements StaffAccessRepository {
  StaffAccessRepositoryImpl(this._remote);

  final StaffAccessRemoteDataSource _remote;

  @override
  ResultFuture<List<StaffMembershipEntity>> getMyStaffMemberships() =>
      runAndCatchFailure(_remote.fetchMyStaffMemberships);

  @override
  ResultFuture<StaffMembershipStatus> activateMyStaffAccount(int compoundId) =>
      runAndCatchFailure(() => _remote.activateMyStaffAccount(compoundId));

  @override
  ResultFuture<Set<String>> getMyCapabilities(int compoundId) =>
      runAndCatchFailure(() => _remote.fetchMyCapabilities(compoundId));

  @override
  ResultFuture<({String? arabic, String? english})> getMyName() =>
      runAndCatchFailure(_remote.fetchMyName);
}

/// The code screen: checks the 6-digit code and can send a new one.
class OtpVerificationCubit extends Cubit<OtpVerificationState> {
  OtpVerificationCubit(this._verifyStaffSignInCode, this._sendStaffSignInCode)
      : super(const OtpVerificationState());

  static const codeLength = 6;

  final VerifyStaffSignInCode _verifyStaffSignInCode;
  final SendStaffSignInCode _sendStaffSignInCode;
  late String _phone;

  /// The last code the server refused, so the same code is not sent twice.
  String? _lastRejectedCode;

  void startVerificationForPhone({
    required String phone,
    required int resendAfterSeconds,
  }) {
    _phone = phone;
    emit(OtpVerificationState(resendAfterSeconds: resendAfterSeconds));
  }

  Future<void> verifyEnteredCode(String code) async {
    if (state.isBusy || state.status == OtpVerificationStatus.verified) return;
    if (code.length != codeLength || code == _lastRejectedCode) return;
    emit(state.copyWith(status: OtpVerificationStatus.verifying));
    final result = await _verifyStaffSignInCode(
      VerifyStaffSignInCodeParams(phone: _phone, code: code),
    );
    if (isClosed) return;
    result.match(
      (failure) {
        _lastRejectedCode = code;
        emit(state.copyWith(
          status: OtpVerificationStatus.failure,
          failure: failure,
        ));
      },
      (_) => emit(state.copyWith(status: OtpVerificationStatus.verified)),
    );
  }

  Future<void> resendSignInCode() async {
    if (state.isBusy) return;
    emit(state.copyWith(status: OtpVerificationStatus.resending));
    final result = await _sendStaffSignInCode(_phone);
    if (isClosed) return;
    result.match(
      (failure) => emit(state.copyWith(
        status: OtpVerificationStatus.failure,
        failure: failure,
      )),
      (request) {
        _lastRejectedCode = null;
        emit(OtpVerificationState(
          resendAfterSeconds: request.resendAfterSeconds,
          codeSendCount: state.codeSendCount + 1,
        ));
      },
    );
  }
}

enum OtpVerificationStatus { idle, verifying, resending, verified, failure }

class OtpVerificationState extends Equatable {
  const OtpVerificationState({
    this.status = OtpVerificationStatus.idle,
    this.resendAfterSeconds = 0,
    this.codeSendCount = 1,
    this.failure,
  });

  final OtpVerificationStatus status;

  /// From the server; changes after every resend.
  final int resendAfterSeconds;

  /// 1 for the first code, +1 for every resend: the screen restarts its
  /// countdowns and clears the boxes when this changes.
  final int codeSendCount;
  final Failure? failure;

  bool get isBusy =>
      status == OtpVerificationStatus.verifying ||
      status == OtpVerificationStatus.resending;

  OtpVerificationState copyWith({
    OtpVerificationStatus? status,
    int? resendAfterSeconds,
    int? codeSendCount,
    Failure? failure,
  }) {
    return OtpVerificationState(
      status: status ?? this.status,
      resendAfterSeconds: resendAfterSeconds ?? this.resendAfterSeconds,
      codeSendCount: codeSendCount ?? this.codeSendCount,
      failure: failure,
    );
  }

  @override
  List<Object?> get props =>
      [status, resendAfterSeconds, codeSendCount, failure];
}

/// The phone screen: checks the number on the device, then asks the server
/// for a sign-in code.
class PhoneSignInCubit extends Cubit<PhoneSignInState> {
  PhoneSignInCubit(this._sendStaffSignInCode) : super(const PhoneSignInState());

  final SendStaffSignInCode _sendStaffSignInCode;

  Future<void> sendSignInCodeToTypedPhone(String typedPhone) async {
    if (state.isSending) return;
    final phone =
        EgyptianMobilePhone.normalizeToInternationalOrNull(typedPhone);
    if (phone == null) {
      // Back to editing first, so the same mistake twice still shows its
      // message (a Cubit ignores a state equal to the current one).
      emit(const PhoneSignInState());
      emit(const PhoneSignInState(
        status: PhoneSignInStatus.failure,
        failure: ValidationFailure(code: 'invalid_phone'),
      ));
      return;
    }
    emit(const PhoneSignInState(status: PhoneSignInStatus.sending));
    final result = await _sendStaffSignInCode(phone);
    if (isClosed) return;
    result.match(
      (failure) => emit(PhoneSignInState(
        status: PhoneSignInStatus.failure,
        failure: failure,
      )),
      (request) => emit(PhoneSignInState(
        status: PhoneSignInStatus.codeSent,
        phoneTheCodeWasSentTo: phone,
        resendAfterSeconds: request.resendAfterSeconds,
      )),
    );
  }

  /// After the code screen opened, so coming back allows sending again.
  void markCodeScreenOpened() => emit(const PhoneSignInState());
}

enum PhoneSignInStatus { editing, sending, codeSent, failure }

class PhoneSignInState extends Equatable {
  const PhoneSignInState({
    this.status = PhoneSignInStatus.editing,
    this.phoneTheCodeWasSentTo,
    this.resendAfterSeconds = 0,
    this.failure,
  });

  final PhoneSignInStatus status;

  /// `201xxxxxxxxx`, set once the code is sent.
  final String? phoneTheCodeWasSentTo;
  final int resendAfterSeconds;
  final Failure? failure;

  bool get isSending => status == PhoneSignInStatus.sending;

  @override
  List<Object?> get props =>
      [status, phoneTheCodeWasSentTo, resendAfterSeconds, failure];
}

/// App-wide: who the signed-in staff member is, which roles and permission
/// codes they hold, and the role they are working as.
class StaffSessionCubit extends Cubit<StaffSessionState> {
  StaffSessionCubit(
    this._loadMyStaffAccess,
    this._getMyCapabilities,
    this._signOutStaff,
  ) : super(const StaffSessionState());

  final LoadMyStaffAccess _loadMyStaffAccess;
  final GetMyCapabilities _getMyCapabilities;
  final SignOutStaff _signOutStaff;

  /// Returns the new state so the caller can decide where to go.
  Future<StaffSessionState> loadMyStaffAccess() async {
    emit(const StaffSessionState(status: StaffSessionStatus.loading));
    final result = await _loadMyStaffAccess(const NoParams());
    final newState = result.match(
      (failure) => StaffSessionState(
        status: StaffSessionStatus.failure,
        failure: failure,
      ),
      (access) => StaffSessionState(
        status: StaffSessionStatus.ready,
        access: access,
        // With one role there is nothing to pick.
        selectedRole: access.roles.length == 1 ? access.roles.first : null,
      ),
    );
    if (!isClosed) emit(newState);
    return newState;
  }

  void selectRole(StaffRole role) {
    final access = state.access;
    if (access == null || !access.roles.contains(role)) return;
    emit(StaffSessionState(
      status: StaffSessionStatus.ready,
      access: access,
      selectedRole: role,
    ));
  }

  /// An admin's change applies at once, so this runs when the app comes
  /// back to the foreground. A failure keeps the last known codes.
  Future<void> refreshMyCapabilities() async {
    final access = state.access;
    if (access == null) return;
    final result = await _getMyCapabilities(access.compoundId);
    if (isClosed) return;
    result.match((_) {}, (capabilities) {
      emit(StaffSessionState(
        status: StaffSessionStatus.ready,
        access: access.copyWithCapabilities(capabilities),
        selectedRole: state.selectedRole,
      ));
    });
  }

  /// Signs out on the server and forgets everything kept here. Even if the
  /// server call fails, the app treats the person as signed out.
  Future<void> signOutAndClearSession() async {
    await _signOutStaff(const NoParams());
    if (!isClosed) {
      emit(const StaffSessionState(status: StaffSessionStatus.signedOut));
    }
  }
}

enum StaffSessionStatus { unknown, loading, ready, failure, signedOut }

class StaffSessionState extends Equatable {
  const StaffSessionState({
    this.status = StaffSessionStatus.unknown,
    this.access,
    this.selectedRole,
    this.failure,
  });

  final StaffSessionStatus status;

  /// Compound, roles and permission codes; set when [status] is ready.
  final StaffAccessEntity? access;

  /// The role the staff member is working as now.
  final StaffRole? selectedRole;
  final Failure? failure;

  List<StaffRole> get roles => access?.roles ?? const [];

  @override
  List<Object?> get props => [status, access, selectedRole, failure];
}

/// The way in and out of the app once it talks to the backend:
/// splash → (saved session?) → roles from the server → role.
abstract final class StaffEntryNavigation {
  static StaffSessionCubit get _session => serviceLocator<StaffSessionCubit>();

  /// With a saved session the staff member skips the sign-in screens.
  static Future<void> continueAfterSplash(BuildContext context) async {
    if (!serviceLocator<AuthRepository>().hasSavedSession) {
      context.go(AppRoutes.signIn);
      return;
    }
    await continueAfterSignIn(context);
  }

  /// Loads the roles from the server and opens the right screen.
  static Future<void> continueAfterSignIn(BuildContext context) async {
    final state = await _session.loadMyStaffAccess();
    if (!context.mounted) return;
    final failure = state.failure;
    if (state.status == StaffSessionStatus.ready) {
      context.go(locationAfterStaffAccessLoaded(state.roles));
      return;
    }
    if (failure != null) context.showFailureMessage(failure);
    // Not staff, or suspended: the session is useless, so end it.
    if (failure is ForbiddenFailure) await _session.signOutAndClearSession();
    if (context.mounted) context.go(AppRoutes.signIn);
  }

  /// From the role picker.
  static void openRole(BuildContext context, StaffRole role) {
    _session.selectRole(role);
    context.go(locationToOpenRole(role));
  }

  /// After "Sign out" is confirmed on any More screen. Without a backend
  /// the design build keeps going back to the role picker.
  static Future<void> signOutAndLeave(BuildContext context) async {
    if (!AppEnv.hasBackend) {
      context.go(AppRoutes.rolePicker);
      return;
    }
    await _session.signOutAndClearSession();
    if (context.mounted) context.go(AppRoutes.signIn);
  }
}

/// Where opening [role] leads: roles that work in shifts start one first
/// (`requires_shift_start` in the database), the others go straight home.
String locationToOpenRole(StaffRole role) =>
    role.requiresShiftStart ? AppRoutes.shiftStartFor(role) : role.homeLocation;

/// Where to go once the staff member's roles are known: straight to the
/// only role, or the role picker (showing only their roles) when several.
String locationAfterStaffAccessLoaded(List<StaffRole> roles) =>
    roles.length == 1 ? locationToOpenRole(roles.first) : AppRoutes.rolePicker;

/// The compound of the signed-in staff member, for every feature's calls.
abstract final class StaffCompound {
  static StaffSessionCubit? get _session =>
      serviceLocator.isRegistered<StaffSessionCubit>()
          ? serviceLocator<StaffSessionCubit>()
          : null;

  static int? get id => _session?.state.access?.compoundId;

  static bool can(String capability) =>
      _session?.state.access?.hasCapability(capability) ?? false;

  static String nameOr(String fallback, {required String languageCode}) =>
      _session?.state.access?.nameIn(languageCode) ?? fallback;

  /// Runs [call] with the compound id, or fails as signed out.
  static ResultFuture<T> run<T>(
    ResultFuture<T> Function(int compoundId) call,
  ) async {
    final compoundId = id;
    if (compoundId == null) return Left(const UnauthenticatedFailure());
    return call(compoundId);
  }
}

class AuthCardHeadingWidget extends StatelessWidget {
  const AuthCardHeadingWidget(
      {super.key, required this.chip, required this.title, required this.line});

  final Widget chip;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        chip,
        Gap.h16,
        Text(title, style: AppTextStyles.title.tint(palette.text)),
        Gap.h4,
        Text(line, style: AppTextStyles.secondary.tint(palette.textSecondary)),
      ],
    );
  }
}

class LoginBody extends StatelessWidget {
  const LoginBody({
    super.key,
    this.role,
    this.phoneController,
    this.isSendingCode = false,
    this.onSendCodePressed,
    this.onFaceIdPressed,
  });

  /// Null when signing in to the backend: the server decides the role.
  final StaffRole? role;
  final TextEditingController? phoneController;
  final bool isSendingCode;
  final VoidCallback? onSendCodePressed;

  /// The Face ID button is hidden when this is null.
  final VoidCallback? onFaceIdPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoginFormCardWidget(
            role: role,
            phoneController: phoneController,
            isSendingCode: isSendingCode,
            onSendCodePressed: onSendCodePressed,
          ),
          Gap.h12,
          LoginFooterWidget(onFaceIdPressed: onFaceIdPressed),
        ],
      ),
    );
  }
}

class LoginFooterWidget extends StatelessWidget {
  const LoginFooterWidget({super.key, this.onFaceIdPressed});

  /// The button is hidden when null (the backend has no Face ID sign-in).
  final VoidCallback? onFaceIdPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onFaceIdPressed != null) ...[
          AppSecondaryButton(
              label: LocaleKeys.authFaceId.tr(),
              icon: AppIcons.scanFace,
              onPressed: onFaceIdPressed),
          Gap.h24,
        ],
        Text(
          LocaleKeys.authNoSignup.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.secondary.tint(context.palette.textSecondary),
        ),
      ],
    );
  }
}

class LoginFormCardWidget extends StatelessWidget {
  const LoginFormCardWidget({
    super.key,
    this.role,
    this.phoneController,
    this.isSendingCode = false,
    this.onSendCodePressed,
  });

  /// Null when signing in to the backend: a neutral staff chip is shown.
  final StaffRole? role;
  final TextEditingController? phoneController;
  final bool isSendingCode;
  final VoidCallback? onSendCodePressed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthCardHeadingWidget(
            chip: AppStatusChip(
              icon: role?.icon ?? AppIcons.shield,
              label: role?.titleKey.tr() ?? LocaleKeys.authStaffChip.tr(),
            ),
            title: LocaleKeys.authLoginHeading.tr(),
            line: LocaleKeys.authLoginLine.tr(),
          ),
          Gap.h20,
          AppPhoneField(
            controller: phoneController,
            label: LocaleKeys.authPhoneLabel.tr(),
            hint: '1055128840',
            helper: LocaleKeys.authPhoneHelper.tr(),
          ),
          Gap.h8,
          AppSelectableCheckboxRow(
              label: LocaleKeys.authRememberMe.tr(), initialValue: true),
          Gap.h20,
          AppPrimaryButton(
              label: LocaleKeys.authSendCode.tr(),
              icon: AppIcons.send,
              isLoading: isSendingCode,
              onPressed: onSendCodePressed),
        ],
      ),
    );
  }
}

class OtpBody extends StatelessWidget {
  const OtpBody({
    super.key,
    required this.phone,
    required this.resendSeconds,
    this.codeLength = 4,
    this.isConfirming = false,
    this.onEditNumberPressed,
    this.onCodeCompleted,
    this.onConfirmPressed,
    this.onResendPressed,
  });

  final String phone;
  final int resendSeconds;
  final int codeLength;
  final bool isConfirming;
  final VoidCallback? onEditNumberPressed;
  final ValueChanged<String>? onCodeCompleted;
  final VoidCallback? onConfirmPressed;
  final VoidCallback? onResendPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: OtpCardWidget(
        phone: phone,
        resendSeconds: resendSeconds,
        codeLength: codeLength,
        isConfirming: isConfirming,
        onEditNumberPressed: onEditNumberPressed,
        onCodeCompleted: onCodeCompleted,
        onConfirmPressed: onConfirmPressed,
        onResendPressed: onResendPressed,
      ),
    );
  }
}

class OtpCardWidget extends StatelessWidget {
  const OtpCardWidget({
    super.key,
    required this.phone,
    required this.resendSeconds,
    this.codeLength = 4,
    this.isConfirming = false,
    this.onEditNumberPressed,
    this.onCodeCompleted,
    this.onConfirmPressed,
    this.onResendPressed,
  });

  final String phone;
  final int resendSeconds;

  /// The backend sends 6-digit codes; the design sample shows 4.
  final int codeLength;
  final bool isConfirming;
  final VoidCallback? onEditNumberPressed;
  final ValueChanged<String>? onCodeCompleted;
  final VoidCallback? onConfirmPressed;
  final VoidCallback? onResendPressed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthCardHeadingWidget(
            chip: AppCountdownChip(initialSeconds: resendSeconds),
            title: LocaleKeys.authOtpHeading.tr(),
            line: LocaleKeys.authOtpSentTo.tr(),
          ),
          OtpPhoneRowWidget(phone: phone, onEditPressed: onEditNumberPressed),
          Gap.h20,
          AppOtpField(length: codeLength, onCompleted: onCodeCompleted),
          Gap.h16,
          Text(
            LocaleKeys.authOtpAutoFill.tr(),
            style: AppTextStyles.secondary.tint(context.palette.textSecondary),
          ),
          Gap.h4,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OtpResendLinkWidget(
              seconds: resendSeconds,
              onResendPressed: onResendPressed,
            ),
          ),
          Gap.h20,
          AppPrimaryButton(
              label: LocaleKeys.authConfirmCode.tr(),
              icon: AppIcons.check,
              isLoading: isConfirming,
              onPressed: onConfirmPressed),
        ],
      ),
    );
  }
}

class OtpPhoneRowWidget extends StatelessWidget {
  const OtpPhoneRowWidget({super.key, required this.phone, this.onEditPressed});

  final String phone;
  final VoidCallback? onEditPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(formatPhoneEnding(phone),
              style: AppTextStyles.rowTitle.tint(context.palette.text)),
        ),
        Gap.w12,
        AppTextLink(
            label: LocaleKeys.authEditNumber.tr(), onPressed: onEditPressed),
      ],
    );
  }
}

class OtpResendLinkWidget extends StatefulWidget {
  const OtpResendLinkWidget(
      {super.key, required this.seconds, this.onResendPressed});

  final int seconds;
  final VoidCallback? onResendPressed;

  @override
  State<OtpResendLinkWidget> createState() => _OtpResendLinkWidgetState();
}

class _OtpResendLinkWidgetState extends State<OtpResendLinkWidget> {
  late int _secondsLeft = widget.seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_secondsLeft <= 0) {
      _timer?.cancel();
      return;
    }
    setState(() => _secondsLeft--);
  }

  void _resend() {
    setState(() => _secondsLeft = widget.seconds);
    _startTimer();
    widget.onResendPressed?.call();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canResend = _secondsLeft <= 0;
    return AppTextLink(
      label: canResend
          ? LocaleKeys.authResend.tr()
          : LocaleKeys.authResendIn
              .tr(namedArgs: {'time': formatCountdown(_secondsLeft)}),
      onPressed: canResend ? _resend : null,
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, required this.role});

  final StaffRole role;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.authLoginTitle.tr()),
      body: LoginBody(
        role: role,
        onSendCodePressed: () => context.push(AppRoutes.otpFor(role)),
        onFaceIdPressed: () => context.go(AppRoutes.shiftStartFor(role)),
      ),
    );
  }
}

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key, required this.role});

  final StaffRole role;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.authOtpTitle.tr()),
      body: OtpBody(
        phone: '01055128840',
        resendSeconds: 59,
        onEditNumberPressed: () => context.pop(),
        onConfirmPressed: () => context.go(AppRoutes.shiftStartFor(role)),
      ),
    );
  }
}

/// Passed from the phone screen to the code screen (GoRouter `extra`).
class StaffSignInCodeArgs {
  const StaffSignInCodeArgs({
    required this.phone,
    required this.resendAfterSeconds,
  });

  /// `201xxxxxxxxx`.
  final String phone;
  final int resendAfterSeconds;
}

/// `/sign-in/code`: the 6-digit code sent by SMS.
class StaffSignInCodeScreen extends StatefulWidget {
  const StaffSignInCodeScreen({super.key, required this.args});

  final StaffSignInCodeArgs args;

  @override
  State<StaffSignInCodeScreen> createState() => _StaffSignInCodeScreenState();
}

class _StaffSignInCodeScreenState extends State<StaffSignInCodeScreen> {
  /// The last complete code typed, for the "Confirm" button.
  String _enteredCode = '';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => serviceLocator<OtpVerificationCubit>()
        ..startVerificationForPhone(
          phone: widget.args.phone,
          resendAfterSeconds: widget.args.resendAfterSeconds,
        ),
      child: BlocConsumer<OtpVerificationCubit, OtpVerificationState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStateChanged,
        builder: (context, state) {
          final cubit = context.read<OtpVerificationCubit>();
          return AppScaffold(
            backRow: AppBackRow(title: LocaleKeys.authOtpTitle.tr()),
            body: OtpBody(
              key: ValueKey(state.codeSendCount),
              phone: widget.args.phone,
              resendSeconds: state.resendAfterSeconds,
              codeLength: OtpVerificationCubit.codeLength,
              isConfirming: state.status == OtpVerificationStatus.verifying,
              onEditNumberPressed: () => context.pop(),
              onCodeCompleted: (code) {
                _enteredCode = code;
                cubit.verifyEnteredCode(code);
              },
              onConfirmPressed: () => cubit.verifyEnteredCode(_enteredCode),
              onResendPressed: cubit.resendSignInCode,
            ),
          );
        },
      ),
    );
  }

  void _onStateChanged(BuildContext context, OtpVerificationState state) {
    if (state.status == OtpVerificationStatus.verified) {
      StaffEntryNavigation.continueAfterSignIn(context);
      return;
    }
    final failure = state.failure;
    if (failure == null) return;
    final attemptsLeft =
        failure is ValidationFailure ? failure.attemptsLeft : null;
    if (attemptsLeft != null) {
      context.showAppMessage(LocaleKeys.authAttemptsLeft
          .tr(namedArgs: {'count': '$attemptsLeft'}));
    } else {
      context.showFailureMessage(failure);
    }
  }
}

/// `/sign-in`: the staff member types the phone the admin registered.
class StaffSignInPhoneScreen extends StatefulWidget {
  const StaffSignInPhoneScreen({super.key});

  @override
  State<StaffSignInPhoneScreen> createState() => _StaffSignInPhoneScreenState();
}

class _StaffSignInPhoneScreenState extends State<StaffSignInPhoneScreen> {
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => serviceLocator<PhoneSignInCubit>(),
      child: BlocConsumer<PhoneSignInCubit, PhoneSignInState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStateChanged,
        builder: (context, state) => AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.authLoginTitle.tr()),
          body: LoginBody(
            phoneController: _phoneController,
            isSendingCode: state.isSending,
            onSendCodePressed: () => context
                .read<PhoneSignInCubit>()
                .sendSignInCodeToTypedPhone(_phoneController.text),
          ),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, PhoneSignInState state) {
    final failure = state.failure;
    if (failure != null) {
      context.showFailureMessage(failure);
      return;
    }
    final phone = state.phoneTheCodeWasSentTo;
    if (state.status != PhoneSignInStatus.codeSent || phone == null) return;
    context.read<PhoneSignInCubit>().markCodeScreenOpened();
    context.push(
      AppRoutes.signInCodeFor(
        phone: phone,
        resendAfterSeconds: state.resendAfterSeconds,
      ),
      extra: StaffSignInCodeArgs(
        phone: phone,
        resendAfterSeconds: state.resendAfterSeconds,
      ),
    );
  }
}

/// Egyptian mobile numbers as the sign-in function accepts them
/// (010 / 011 / 012 / 015).
abstract final class EgyptianMobilePhone {
  static const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  static final RegExp _validInternational = RegExp(r'^201[0125]\d{8}$');

  /// What the person typed → `201xxxxxxxxx`, or null when it is not a valid
  /// Egyptian mobile. Accepts `1xxxxxxxxx`, `01xxxxxxxxx`, `201xxxxxxxxx`,
  /// `+201xxxxxxxxx`, spaces, dashes and Arabic digits.
  static String? normalizeToInternationalOrNull(String typed) {
    final digits = _westernDigitsOnly(typed);
    final international = switch (digits.length) {
      10 when digits.startsWith('1') => '20$digits',
      11 when digits.startsWith('01') => '2$digits',
      12 when digits.startsWith('201') => digits,
      _ => null,
    };
    if (international == null) return null;
    return _validInternational.hasMatch(international) ? international : null;
  }

  static String _westernDigitsOnly(String text) {
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      final char = String.fromCharCode(rune);
      final arabicIndex = _arabicDigits.indexOf(char);
      if (arabicIndex >= 0) {
        buffer.write(arabicIndex);
      } else if (rune >= 0x30 && rune <= 0x39) {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }
}
