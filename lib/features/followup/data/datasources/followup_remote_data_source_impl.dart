import '../../../../core/network/rpc_client.dart';
import '../../../../core/utils/json_search.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/followup_backend_entities.dart';
import 'followup_remote_data_source.dart';

/// Section W4-03 of the API guide (ratings and their review).
class FollowupRemoteDataSourceImpl implements FollowupRemoteDataSource {
  FollowupRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  static double _double(Object? value) => switch (value) {
        final num number => number.toDouble(),
        final String text => double.tryParse(text) ?? 0,
        _ => 0,
      };

  static RatingRowEntity _ratingOf(DataMap json) => RatingRowEntity(
        id: json.findFirstString(const ['id', 'rating_id'], maxDepth: 0) ?? '',
        stars: json.findFirstInt(const ['stars'], maxDepth: 1) ?? 0,
        workOrderId: json.findFirstString(const ['work_order_id']),
        comment: json.findFirstString(const ['comment']),
        isLow: json.readBoolOrDefault('is_low'),
        reviewState: json.findFirstString(const ['review_state']),
        technicianName: json.findFirstString(const [
          'technician_first_name_a',
          'technician_first_name',
          'technician_name',
          'first_name_a',
          'first_name',
        ]),
        trade: json.findFirstString(const ['trade']),
        unitName: json.findFirstString(const ['unit_name']),
        createdAt: json.findFirstLocalDateTime(const ['created_at']),
      );

  @override
  Future<FollowupHomeEntity> getHome(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'followup_home',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    final low = json.readMapOrNull('low_to_review');
    return FollowupHomeEntity(
      averageStars: _double(json['average_stars']),
      lowCount: json.readIntOrNull('low_count') ?? 0,
      lowToReview: low == null || low.isEmpty ? null : _ratingOf(low),
    );
  }

  @override
  Future<List<RatingRowEntity>> getRatings({
    required int compoundId,
    required String filter,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('ratings_list', {
      'p_compound_id': compoundId,
      'p_filter': filter,
    });
    return rows.map(_ratingOf).toList(growable: false);
  }

  @override
  Future<RatingRowEntity> getRating(String ratingId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'rating_detail',
          {'p_rating_id': ratingId},
        ) ??
        const <String, dynamic>{};
    return _ratingOf({...json, 'id': ratingId});
  }

  @override
  Future<List<TechnicianScoreEntity>> getByTechnician({
    required int compoundId,
    required String period,
  }) async {
    final rows =
        await _rpc.callRpcFunctionReturningList('ratings_by_technician', {
      'p_compound_id': compoundId,
      'p_period': period,
    });
    return [
      for (final row in rows)
        TechnicianScoreEntity(
          name: row.readStringOrNull('first_name_a') ??
              row.readStringOrDefault('first_name'),
          averageStars: _double(row['average_stars']),
          ratingCount: row.readIntOrNull('rating_count') ?? 0,
        ),
    ];
  }

  @override
  Future<void> closeRating(String ratingId) =>
      _rpc.callRpcFunction('close_rating', {'p_rating_id': ratingId});

  @override
  Future<void> reopenFromRating(String ratingId) =>
      _rpc.callRpcFunction('reopen_from_rating', {'p_rating_id': ratingId});
}
