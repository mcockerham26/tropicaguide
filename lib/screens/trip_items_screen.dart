import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TripItemsScreen extends StatelessWidget {
  final String tripId;
  final String title;
  final String collectionName;
  final String itemLabel;
  final bool checkable;

  const TripItemsScreen({
    super.key,
    required this.tripId,
    required this.title,
    required this.collectionName,
    required this.itemLabel,
    this.checkable = false,
  });

  Future<void> addItem(
    BuildContext context,
    CollectionReference<Map<String, dynamic>> items,
  ) async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Add $itemLabel'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: itemLabel,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isNotEmpty) {
                Navigator.pop(dialogContext, value);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (result != null && context.mounted) {
      try {
        await items.add({
          'name': result,
          'completed': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Unable to add item: $e')));
        }
      }
    }
  }

  Future<void> updateItem(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Unable to update item: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please sign in.')));
    }

    final items = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('trips')
        .doc(tripId)
        .collection(collectionName);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: items.orderBy('createdAt').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Unable to load items: ${snapshot.error}'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final documents = snapshot.data?.docs ?? [];

          if (documents.isEmpty) {
            return Center(child: Text('No items yet. Tap + to add one.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: documents.length,
            itemBuilder: (context, index) {
              final document = documents[index];
              final data = document.data();
              final completed = data['completed'] == true;

              return Card(
                child: ListTile(
                  leading: checkable
                      ? Checkbox(
                          value: completed,
                          onChanged: (value) => updateItem(
                            context,
                            () => document.reference.update({
                              'completed': value ?? false,
                            }),
                          ),
                        )
                      : const Icon(Icons.event, color: Colors.teal),
                  title: Text(
                    data['name']?.toString() ?? '',
                    style: TextStyle(
                      decoration: completed
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () =>
                        updateItem(context, () => document.reference.delete()),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => addItem(context, items),
        child: const Icon(Icons.add),
      ),
    );
  }
}
