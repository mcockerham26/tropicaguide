import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../widgets/trip_card.dart';
import 'create_trip_screen.dart';
import 'trip_details_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Trips")),
      body: ListView.builder(
        itemCount: sampleTrips.length,
        itemBuilder: (context, index) {
          return TripCard(
            trip: sampleTrips[index],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      TripDetailsScreen(tripTitle: sampleTrips[index].title),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateTripScreen()),
          );
        },
      ),
    );
  }
}
