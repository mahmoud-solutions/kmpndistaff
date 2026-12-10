enum GatePlateResult {
  registered('registered'),
  unknown('unknown');

  const GatePlateResult(this.pathValue);

  final String pathValue;

  static GatePlateResult fromPath(String? value) =>
      GatePlateResult.values.firstWhere((result) => result.pathValue == value,
          orElse: () => GatePlateResult.unknown);
}
