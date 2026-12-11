import 'package:flutter/material.dart';

class ActivitySearchScreen extends StatefulWidget {
  const ActivitySearchScreen({super.key});

  @override
  State<ActivitySearchScreen> createState() => _ActivitySearchScreenState();
}

class _ActivitySearchScreenState extends State<ActivitySearchScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> allActivities = [
    {
      "name": "Georgia Aquarium",
      "location": "Atlanta",
      "category": "Entertainment",
      "cost": "\$40",
    },
    {
      "name": "Stone Mountain Park",
      "location": "Stone Mountain",
      "category": "Outdoor",
      "cost": "\$20",
    },
    {
      "name": "World of Coca-Cola",
      "location": "Atlanta",
      "category": "Museum",
      "cost": "\$25",
    },
    {
      "name": "Zoo Atlanta",
      "location": "Atlanta",
      "category": "Family",
      "cost": "\$35",
    },
  ];

  List<Map<String, dynamic>> filteredActivities = [];

  @override
  void initState() {
    super.initState();
    filteredActivities = allActivities;
  }

  void searchActivities(String query) {
    setState(() {
      filteredActivities = allActivities
          .where(
            (activity) =>
                activity["name"].toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Activity Search")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search Activities",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: searchActivities,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredActivities.length,
              itemBuilder: (context, index) {
                final activity = filteredActivities[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.location_on, color: Colors.teal),
                    title: Text(activity["name"]),
                    subtitle: Text(
                      "${activity["location"]} • ${activity["category"]}",
                    ),
                    trailing: Text(activity["cost"]),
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
