import 'package:flutter/widgets.dart';

class SecurityListMapScopeWidget extends StatefulWidget {
  const SecurityListMapScopeWidget({
    super.key,
    required this.builder,
    this.initialMapView = false,
  });

  final Widget Function(
          BuildContext context, bool isMapView, ValueChanged<int> onViewChanged)
      builder;
  final bool initialMapView;

  @override
  State<SecurityListMapScopeWidget> createState() =>
      _SecurityListMapScopeWidgetState();
}

class _SecurityListMapScopeWidgetState
    extends State<SecurityListMapScopeWidget> {
  late bool _isMapView = widget.initialMapView;

  void _changeView(int index) => setState(() => _isMapView = index == 1);

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _isMapView, _changeView);
}
