/// The three daily shifts (`p_period` in the schedule). Their times come
/// from the compound's `shifts` setting on the server.
enum ShiftPeriod {
  morning('morning'),
  evening('evening'),
  night('night');

  const ShiftPeriod(this.code);

  final String code;

  static ShiftPeriod? fromCodeOrNull(String? value) {
    for (final period in ShiftPeriod.values) {
      if (period.code == value) return period;
    }
    return null;
  }
}
