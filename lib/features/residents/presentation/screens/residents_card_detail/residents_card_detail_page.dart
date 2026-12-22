import 'package:flutter/widgets.dart';

import '../../../domain/entities/residents_backend_entities.dart';
import 'residents_card_detail_screen.dart';

class ResidentsCardDetailPage extends StatelessWidget {
  const ResidentsCardDetailPage({super.key, required this.card});

  final ResidentCardRowEntity card;

  @override
  Widget build(BuildContext context) => ResidentsCardDetailScreen(card: card);
}
