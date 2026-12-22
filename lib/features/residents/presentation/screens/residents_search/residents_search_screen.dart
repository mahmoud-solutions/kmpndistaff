import 'package:flutter/widgets.dart';

import '../../../../../core/widgets/app_scaffold.dart';
import 'widgets/residents_search_view_body.dart';

class ResidentsSearchScreen extends StatelessWidget {
  const ResidentsSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      hasTabBar: true,
      body: ResidentsSearchViewBody(),
    );
  }
}
