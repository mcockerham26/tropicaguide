import 'invite_screen.dart';
import 'ai_suggestions.dart';
import 'activity_search_screen.dart';

import 'package:flutter/material.dart';

import 'itinerary_screen.dart';
import 'checklist_screen.dart';
import 'packing_list_screen.dart';

class TripDetailsScreen extends StatelessWidget {
  final String tripTitle;
  final String tripId;
  final String? ownerId;
  final String role;

  const TripDetailsScreen({
    super.key,
    required this.tripTitle,
    this.ownerId,
    this.role = 'owner',
    required this.tripId,
  });

  @override
  Widget build(BuildContext context) {
    void openScreen(Widget screen) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    }

    return Scaffold(
      appBar: AppBar(title: Text(tripTitle)),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
        children: [
          _FeatureCard(
            title: 'Itinerary',
            icon: Icons.calendar_today,
            onTap: () => openScreen(
              ItineraryScreen(tripId: tripId, ownerId: ownerId, role: role),
            ),
          ),
          _FeatureCard(
            title: 'Activities',
            icon: Icons.search,
            onTap: () => openScreen(
              ActivitySearchScreen(
                tripId: tripId,
                ownerId: ownerId,
                role: role,
              ),
            ),
          ),
          _FeatureCard(
            title: 'Checklists',
            icon: Icons.check_circle,
            onTap: () => openScreen(
              ChecklistScreen(tripId: tripId, ownerId: ownerId, role: role),
            ),
          ),
          _FeatureCard(
            title: 'Packing List',
            icon: Icons.luggage,
            onTap: () => openScreen(
              PackingListScreen(tripId: tripId, ownerId: ownerId, role: role),
            ),
          ),
          _FeatureCard(
            title: 'AI Suggestions',
            icon: Icons.smart_toy,
            onTap: () => openScreen(
              AISuggestionsScreen(tripId: tripId, ownerId: ownerId, role: role),
            ),
          ),
          _FeatureCard(
            title: 'Invite',
            icon: Icons.people,
            onTap: () {
              if (role == 'owner') {
                openScreen(InviteScreen(tripId: tripId));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Only the owner can invite travelers.'),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.teal),
            const SizedBox(height: 10),
            Text(title),
          ],
        ),
      ),
    );
  }
}
