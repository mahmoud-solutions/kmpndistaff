typedef DataMap = Map<String, dynamic>;
typedef DataList = List<DataMap>;

/// Lenient readers for backend JSON: a missing or wrongly typed field gives
/// null (or the default) instead of a crash.
extension JsonReadX on DataMap {
  String? readStringOrNull(String key) {
    final value = this[key];
    if (value == null) return null;
    final text = value.toString();
    return text.isEmpty ? null : text;
  }

  String readStringOrDefault(String key, [String fallback = '']) =>
      readStringOrNull(key) ?? fallback;

  int? readIntOrNull(String key) => switch (this[key]) {
        final int value => value,
        final num value => value.toInt(),
        final String value => int.tryParse(value),
        _ => null,
      };

  double? readDoubleOrNull(String key) => switch (this[key]) {
        final num value => value.toDouble(),
        final String value => double.tryParse(value),
        _ => null,
      };

  bool readBoolOrDefault(String key, {bool fallback = false}) =>
      switch (this[key]) {
        final bool value => value,
        'true' => true,
        'false' => false,
        _ => fallback,
      };

  DateTime? readLocalDateTimeOrNull(String key) {
    final value = this[key];
    return value is String ? DateTime.tryParse(value)?.toLocal() : null;
  }

  DataMap? readMapOrNull(String key) {
    final value = this[key];
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }

  DataList readListOfMaps(String key) {
    final value = this[key];
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  List<String> readListOfStrings(String key) {
    final value = this[key];
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item != null) item.toString(),
    ];
  }
}
