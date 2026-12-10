import 'json_x.dart';

/// For answers whose exact key names are not documented: looks for the
/// first of [keys] in the map, then in the maps nested inside it
/// (breadth-first, up to [maxDepth] levels down).
extension JsonSearchX on DataMap {
  Object? findFirstValue(List<String> keys, {int maxDepth = 2}) {
    var level = <Map>[this];
    for (var depth = 0; depth <= maxDepth && level.isNotEmpty; depth++) {
      for (final map in level) {
        for (final key in keys) {
          final value = map[key];
          if (value != null && value is! Map && value is! List) return value;
        }
      }
      level = [
        for (final map in level)
          for (final value in map.values)
            if (value is Map) value,
      ];
    }
    return null;
  }

  String? findFirstString(List<String> keys, {int maxDepth = 2}) {
    final value = findFirstValue(keys, maxDepth: maxDepth);
    if (value == null) return null;
    final text = value.toString();
    return text.isEmpty ? null : text;
  }

  int? findFirstInt(List<String> keys, {int maxDepth = 2}) =>
      switch (findFirstValue(keys, maxDepth: maxDepth)) {
        final num value => value.toInt(),
        final String value => int.tryParse(value),
        _ => null,
      };

  DateTime? findFirstLocalDateTime(List<String> keys, {int maxDepth = 2}) {
    final value = findFirstValue(keys, maxDepth: maxDepth);
    return value is String ? DateTime.tryParse(value)?.toLocal() : null;
  }

  /// The first nested map found under one of [keys].
  DataMap? findFirstMap(List<String> keys) {
    for (final key in keys) {
      final value = this[key];
      if (value is Map) return Map<String, dynamic>.from(value);
    }
    return null;
  }
}
