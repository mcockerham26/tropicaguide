import 'package:flutter/material.dart';

class AiSuggestionsScreen extends StatelessWidget {
  const AiSuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final suggestions = [
      {
        "title": "Georgia Aquarium Visit",
        "reason": "Matches entertainment interests and fits budget.",
        "score": "95%",
      },
      {
        "title": "Downtown Lunch",
        "reason": "Convenient location between activities.",
        "score": "90%",
      },
      {
        "title": "World of Coca-Cola",
        "reason": "Popular attraction with available time slot.",
        "score": "87%",
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("AI Suggestions")),
      body: ListView.builder(
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          final suggestion = suggestions[index];

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            elevation: 3,
            child: ListTile(
              leading: const Icon(
                Icons.smart_toy,
                color: Colors.teal,
                size: 32,
              ),
              title: Text(suggestion["title"]!),
              subtitle: Text(suggestion["reason"]!),
              trailing: Chip(
                label: Text(suggestion["score"]!),
                backgroundColor: Colors.teal.shade100,
              ),
            ),
          );
        },
      ),
    );
  }
}
