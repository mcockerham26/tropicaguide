import 'package:flutter/material.dart';

class ChecklistTile extends StatelessWidget {
  final String title;
  final bool completed;
  final Function(bool?) onChanged;

  const ChecklistTile({
    super.key,
    required this.title,
    required this.completed,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: CheckboxListTile(
        title: Text(title),
        value: completed,
        onChanged: onChanged,
      ),
    );
  }
}
