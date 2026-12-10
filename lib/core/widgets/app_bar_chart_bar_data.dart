class AppBarChartBarData {
  const AppBarChartBarData(
      {required this.label,
      required this.value,
      this.showsLabel = true,
      this.peakLabel});

  final String label;
  final int value;
  final bool showsLabel;
  final String? peakLabel;
}
