/// What the guard found at a patrol point (`scan_patrol_point.p_result`).
enum GatePatrolResult {
  ok('ok'),
  problem('problem'),
  tagMissing('tag_missing');

  const GatePatrolResult(this.code);

  final String code;
}
