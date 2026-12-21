import 'package:flutter/widgets.dart';

import '../../../domain/entities/desk_backend_entities.dart';
import 'desk_lost_item_detail_screen.dart';

class DeskLostItemDetailPage extends StatelessWidget {
  const DeskLostItemDetailPage({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  @override
  Widget build(BuildContext context) => DeskLostItemDetailScreen(item: item);
}
