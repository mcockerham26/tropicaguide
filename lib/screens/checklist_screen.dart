import 'package:flutter/material.dart';

import 'trip_items_screen.dart';

class ChecklistScreen extends StatelessWidget {
  final String tripId;

  const ChecklistScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    return TripItemsScreen(
      tripId: tripId,
      title: 'Checklists',
      collectionName: 'checklists',
      itemLabel: 'Task',
      checkable: true,
    );
  }
}
