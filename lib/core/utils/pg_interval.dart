/// Reads a Postgres `interval` as PostgREST sends it, for example
/// `03:04:05.12`, `2 days 03:04:05` or `1 day`. Null when it is not one.
Duration? parsePgInterval(Object? value) {
  if (value is! String) return null;
  final match = RegExp(
    r'^(?:(-?\d+) days?)?\s*(?:(-?)(\d+):(\d{2}):(\d{2})(?:\.\d+)?)?$',
  ).firstMatch(value.trim());
  if (match == null || (match.group(1) == null && match.group(3) == null)) {
    return null;
  }
  final days = int.parse(match.group(1) ?? '0');
  final sign = match.group(2) == '-' ? -1 : 1;
  final clock = Duration(
    hours: int.parse(match.group(3) ?? '0'),
    minutes: int.parse(match.group(4) ?? '0'),
    seconds: int.parse(match.group(5) ?? '0'),
  );
  return Duration(days: days) + clock * sign;
}
