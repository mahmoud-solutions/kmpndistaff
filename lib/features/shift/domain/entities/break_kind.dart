/// The break types the server accepts (`start_break.p_kind`).
///
/// [defaultMinutes] mirrors the `break_minutes` setting (prayer 15, food 30,
/// rest 15). It is only used to show the expected end before the break
/// starts; once started, the server's `ends_at` is shown instead.
/// `tech_pause` is the technicians' pause and needs a reason code.
enum BreakKind {
  prayer('prayer', 15),
  food('food', 30),
  rest('rest', 15),
  techPause('tech_pause', 30);

  const BreakKind(this.code, this.defaultMinutes);

  final String code;
  final int defaultMinutes;

  /// The kinds offered on the break screen, in the order of the design.
  static const List<BreakKind> selectableOnBreakScreen = [prayer, food, rest];

  static BreakKind? fromCodeOrNull(String? value) {
    for (final kind in BreakKind.values) {
      if (kind.code == value) return kind;
    }
    return null;
  }
}
