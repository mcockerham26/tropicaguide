import 'package:flutter/material.dart';

import 'trip_items_screen.dart';

class ChecklistScreen extends StatelessWidget {
  final String tripId;
  final String? ownerId;
  final String role;

  const ChecklistScreen({
    super.key,
    this.ownerId,
    this.role = 'owner',
    required this.tripId,
  });

  @override
  Widget build(BuildContext context) {
    return TripItemsScreen(
      tripId: tripId,
      ownerId: ownerId,
      role: role,
      title: 'Checklists',
      collectionName: 'checklists',
      itemLabel: 'Task',
      checkable: true,
    );
  }
}
