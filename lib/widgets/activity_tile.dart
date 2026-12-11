import 'package:flutter/material.dart';

class ActivityTile extends StatelessWidget {
  final String activityName;
  final String time;
  final VoidCallback? onDelete;

  const ActivityTile({
    super.key,
    required this.activityName,
    required this.time,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: const Icon(Icons.place, color: Colors.teal),
        title: Text(activityName),
        subtitle: Text(time),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
