import 'package:flutter/material.dart';

import 'trip_items_screen.dart';

class PackingListScreen extends StatelessWidget {
  final String tripId;

  const PackingListScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    return TripItemsScreen(
      tripId: tripId,
      title: 'Packing List',
      collectionName: 'packing',
      itemLabel: 'Packing Item',
      checkable: true,
    );
  }
}
