import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/edge_function_client.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/otp_request_entity.dart';
import '../models/otp_request_model.dart';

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
