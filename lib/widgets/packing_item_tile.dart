import 'package:flutter/material.dart';

class PackingItemTile extends StatelessWidget {
  final String itemName;
  final bool packed;
  final Function(bool?) onChanged;

  const PackingItemTile({
    super.key,
    required this.itemName,
    required this.packed,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: CheckboxListTile(
        secondary: const Icon(Icons.luggage, color: Colors.teal),
        title: Text(itemName),
        value: packed,
        onChanged: onChanged,
      ),
    );
  }
}
