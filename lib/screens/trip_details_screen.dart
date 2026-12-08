import 'package:flutter/material.dart';

class TripDetailsScreen extends StatelessWidget {
  final String tripTitle;

  const TripDetailsScreen({super.key, required this.tripTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tripTitle)),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        children: const [
          _FeatureCard(title: "Itinerary", icon: Icons.calendar_today),
          _FeatureCard(title: "Activities", icon: Icons.search),
          _FeatureCard(title: "Checklists", icon: Icons.check_circle),
          _FeatureCard(title: "Packing List", icon: Icons.luggage),
          _FeatureCard(title: "AI Suggestions", icon: Icons.smart_toy),
          _FeatureCard(title: "Invite", icon: Icons.people),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String title;
  final IconData icon;

  const _FeatureCard({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () {},
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50),
            const SizedBox(height: 10),
            Text(title),
          ],
        ),
      ),
    );
  }
}
