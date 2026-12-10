import 'package:supabase_flutter/supabase_flutter.dart';

import '../utils/json_x.dart';

/// Calls the database functions (RPCs). Every read and every change in the
/// app is one RPC; the app never writes a table directly.
///
/// Errors are thrown as `PostgrestException`; repositories wrap calls in
/// `runAndCatchFailure` to turn them into a `Failure`.
class RpcClient {
  RpcClient(this._client);

  final SupabaseClient _client;

  /// Null values are left out, so optional parameters keep their defaults.
  Future<Object?> callRpcFunction(String function, [DataMap? params]) {
    return _client.rpc<Object?>(
      function,
      params: params == null ? null : _withoutNulls(params),
    );
  }

  /// For functions whose parameters have no default but may be null (for
  /// example an optional photo path): every key is sent, nulls included.
  Future<Object?> callRpcFunctionKeepingNulls(
    String function,
    DataMap params,
  ) {
    return _client.rpc<Object?>(function, params: params);
  }

  /// For functions that return a table (a list of rows).
  Future<DataList> callRpcFunctionReturningList(
    String function, [
    DataMap? params,
  ]) async {
    final result = await callRpcFunction(function, params);
    if (result == null) return const [];
    if (result is List) {
      return [
        for (final row in result)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    }
    throw FormatException('RPC $function: expected a list, got $result');
  }

  /// For functions that return one object (jsonb or a single row).
  /// Null when the function returned nothing.
  Future<DataMap?> callRpcFunctionReturningObject(
    String function, [
    DataMap? params,
  ]) async {
    final result = await callRpcFunction(function, params);
    if (result == null) return null;
    if (result is Map) return Map<String, dynamic>.from(result);
    if (result is List) {
      if (result.isEmpty) return null;
      final first = result.first;
      if (first is Map) return Map<String, dynamic>.from(first);
    }
    throw FormatException('RPC $function: expected an object, got $result');
  }

  /// For functions that return one plain value (text[], int, bool, …).
  Future<T> callRpcFunctionReturningScalar<T>(
    String function, [
    DataMap? params,
  ]) async {
    final result = await callRpcFunction(function, params);
    if (result is T) return result;
    throw FormatException('RPC $function: expected $T, got $result');
  }

  static DataMap _withoutNulls(DataMap params) => {
        for (final entry in params.entries)
          if (entry.value != null) entry.key: entry.value,
      };
}
