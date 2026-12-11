import 'package:flutter/material.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  List<String> activities = [
    "Visit Aquarium",
    "Lunch Downtown",
    "Museum Tour",
    "Beach Walk",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trip Itinerary")),
      body: ReorderableListView(
        children: [
          for (int index = 0; index < activities.length; index++)
            Card(
              key: ValueKey(activities[index]),
              child: ListTile(
                leading: const Icon(Icons.drag_handle),
                title: Text(activities[index]),
                subtitle: Text("Activity ${index + 1}"),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    setState(() {
                      activities.removeAt(index);
                    });
                  },
                ),
              ),
            ),
        ],
        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (newIndex > oldIndex) {
              newIndex--;
            }

            final item = activities.removeAt(oldIndex);

            activities.insert(newIndex, item);
          });
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) {
              final controller = TextEditingController();

              return AlertDialog(
                title: const Text("Add Activity"),
                content: TextField(
                  controller: controller,
                  decoration: const InputDecoration(labelText: "Activity Name"),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text("Cancel"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (controller.text.isNotEmpty) {
                        setState(() {
                          activities.add(controller.text);
                        });
                      }

                      Navigator.pop(context);
                    },
                    child: const Text("Add"),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
