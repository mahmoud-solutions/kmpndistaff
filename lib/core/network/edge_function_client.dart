import 'package:supabase_flutter/supabase_flutter.dart';

import '../utils/json_x.dart';

/// Calls the Edge Functions (sign-in codes, QR signing, gate scans,
/// payments, PDFs).
///
/// Every answer is the envelope `{data, error, meta}`; this returns `data`.
/// Errors are thrown as `FunctionException`, mapped by
/// `mapExceptionToFailure`.
class EdgeFunctionClient {
  EdgeFunctionClient(this._client);

  final SupabaseClient _client;

  Future<Object?> invokeEdgeFunction(String path, {DataMap? body}) async {
    final response = await _client.functions.invoke(path, body: body);
    final envelope = response.data;
    if (envelope is Map) return envelope['data'];
    return envelope;
  }

  /// For functions whose `data` is an object.
  Future<DataMap> invokeEdgeFunctionReturningObject(
    String path, {
    DataMap? body,
  }) async {
    final data = await invokeEdgeFunction(path, body: body);
    if (data is Map) return Map<String, dynamic>.from(data);
    throw FormatException('Edge function $path: expected an object, got $data');
  }
}
