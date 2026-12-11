import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ActivitySearchScreen extends StatefulWidget {
  final String tripId;
  final String? ownerId;
  final String role;

  const ActivitySearchScreen({
    super.key,
    this.ownerId,
    this.role = 'owner',
    required this.tripId,
  });

  @override
  State<ActivitySearchScreen> createState() => _ActivitySearchScreenState();
}

class _ActivitySearchScreenState extends State<ActivitySearchScreen> {
  String search = '';
  String category = 'All';
  double budget = 500;

  final List<Map<String, dynamic>> activities = [
    {
      'name': 'Cancun Beach',
      'location': 'Cancun, Mexico',
      'category': 'Outdoor',
      'cost': 0,
    },
    {
      'name': 'Snorkeling Tour',
      'location': 'Cancun, Mexico',
      'category': 'Adventure',
      'cost': 65,
    },
    {
      'name': 'Chichen Itza Tour',
      'location': 'Cancun, Mexico',
      'category': 'Culture',
      'cost': 95,
    },
    {
      'name': 'Mexican Food Tour',
      'location': 'Cancun, Mexico',
      'category': 'Food',
      'cost': 45,
    },
    {
      'name': 'Sunset Cruise',
      'location': 'Cancun, Mexico',
      'category': 'Adventure',
      'cost': 85,
    },
    {
      'name': 'Local Market',
      'location': 'Cancun, Mexico',
      'category': 'Shopping',
      'cost': 20,
    },
    {
      'name': 'Georgia Aquarium',
      'location': 'Atlanta, Georgia',
      'category': 'Culture',
      'cost': 50,
    },
    {
      'name': 'Piedmont Park',
      'location': 'Atlanta, Georgia',
      'category': 'Outdoor',
      'cost': 0,
    },
    {
      'name': 'Atlanta Food Tour',
      'location': 'Atlanta, Georgia',
      'category': 'Food',
      'cost': 55,
    },
    {
      'name': 'South Beach',
      'location': 'Miami, Florida',
      'category': 'Outdoor',
      'cost': 0,
    },
    {
      'name': 'Miami Boat Tour',
      'location': 'Miami, Florida',
      'category': 'Adventure',
      'cost': 45,
    },
    {
      'name': 'Wynwood Art Walk',
      'location': 'Miami, Florida',
      'category': 'Culture',
      'cost': 15,
    },
    {
      'name': 'Central Park',
      'location': 'New York',
      'category': 'Outdoor',
      'cost': 0,
    },
    {
      'name': 'Museum Visit',
      'location': 'New York',
      'category': 'Culture',
      'cost': 30,
    },
    {
      'name': 'Broadway Show',
      'location': 'New York',
      'category': 'Culture',
      'cost': 120,
    },
  ];

  Future<void> addActivity(Map<String, dynamic> activity) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.ownerId ?? user.uid)
          .collection('trips')
          .doc(widget.tripId)
          .collection('itinerary')
          .add({
            'name': activity['name'],
            'location': activity['location'],
            'category': activity['category'],
            'cost': activity['cost'],
            'start': 540,
            'end': 600,
            'order': DateTime.now().millisecondsSinceEpoch,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${activity['name']} added. Set its date '
              'and time in your itinerary.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Unable to save: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = activities.where((activity) {
      final query = search.toLowerCase();

      final matchesSearch =
          activity['name'].toString().toLowerCase().contains(query) ||
          activity['location'].toString().toLowerCase().contains(query);

      final matchesCategory =
          category == 'All' || activity['category'] == category;

      final matchesBudget = (activity['cost'] as num) <= budget;

      return matchesSearch && matchesCategory && matchesBudget;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Explore Activities')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search location or activity',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() => search = value);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      [
                        'All',
                        'Outdoor',
                        'Adventure',
                        'Culture',
                        'Food',
                        'Shopping',
                      ].map((value) {
                        return DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                  onChanged: (value) {
                    setState(() => category = value ?? 'All');
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'Maximum activity cost: '
                  '\$${budget.toStringAsFixed(0)}',
                ),
                Slider(
                  value: budget,
                  min: 0,
                  max: 500,
                  divisions: 100,
                  label: '\$${budget.toStringAsFixed(0)}',
                  onChanged: (value) {
                    setState(() => budget = value);
                  },
                ),
                Text('${filtered.length} matching activities'),
                const Text(
                  'Sample catalog — estimated prices, '
                  'not live availability.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'No matching activities. '
                      'Try changing your filters.',
                    ),
                  )
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final activity = filtered[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        child: ListTile(
                          leading: const Icon(
                            Icons.explore,
                            color: Colors.teal,
                          ),
                          title: Text(activity['name']),
                          subtitle: Text(
                            '${activity['location']}\n'
                            '${activity['category']} • '
                            '\$${activity['cost']}',
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            tooltip: 'Add to itinerary',
                            icon: const Icon(Icons.add_circle),
                            onPressed: widget.role == 'viewer'
                                ? null
                                : () => addActivity(activity),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
