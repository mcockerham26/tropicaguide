import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TripItemsScreen extends StatelessWidget {
  final String tripId;
  final String? ownerId;
  final String role;
  final String title;
  final String collectionName;
  final String itemLabel;
  final bool checkable;

  const TripItemsScreen({
    super.key,
    this.ownerId,
    this.role = 'owner',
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
        if (collectionName == 'packing') {
          final normalized = result.trim().toLowerCase().replaceAll(
            RegExp(r'\s+'),
            ' ',
          );

          final itemId = Uri.encodeComponent(normalized);
          final reference = items.doc('item_$itemId');

          await FirebaseFirestore.instance.runTransaction((transaction) async {
            final existing = await transaction.get(reference);

            if (existing.exists) {
              throw StateError('This packing item already exists.');
            }

            transaction.set(reference, {
              'name': result.trim(),
              'completed': false,
              'createdAt': FieldValue.serverTimestamp(),
            });
          });
        } else {
          await items.add({
            'name': result,
            'completed': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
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

  Future<void> assignItem(
    BuildContext context,
    DocumentReference<Map<String, dynamic>> reference,
    String currentOwner,
  ) async {
    if (role == 'viewer') return;

    String assignedTo = currentOwner;

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Assign Task'),
        content: TextFormField(
          initialValue: currentOwner,
          onChanged: (value) => assignedTo = value,
          decoration: const InputDecoration(
            labelText: 'Traveler name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, assignedTo.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && context.mounted) {
      await updateItem(context, () => reference.update({'assignedTo': result}));
    }
  }

  Future<void> resetChecklist(
    BuildContext context,
    CollectionReference<Map<String, dynamic>> items,
  ) async {
    if (role == 'viewer') return;

    await updateItem(context, () async {
      final snapshot = await items.get(const GetOptions(source: Source.server));

      if (snapshot.docs.length > 500) {
        throw StateError('Checklist exceeds reset limit.');
      }

      final batch = FirebaseFirestore.instance.batch();

      for (final doc in snapshot.docs) {
        final data = doc.data();

        if (data['savedCompleted'] == null) {
          batch.update(doc.reference, {
            'savedCompleted': data['completed'] == true,
            'completed': false,
          });
        } else {
          batch.update(doc.reference, {'completed': false});
        }
      }

      await batch.commit();

      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Checklist reset.')));
      }
    });
  }

  Future<void> restoreChecklist(
    BuildContext context,
    CollectionReference<Map<String, dynamic>> items,
  ) async {
    if (role == 'viewer') return;

    await updateItem(context, () async {
      final snapshot = await items.get(const GetOptions(source: Source.server));

      if (snapshot.docs.length > 500) {
        throw StateError('Checklist exceeds restore limit.');
      }

      final batch = FirebaseFirestore.instance.batch();

      for (final doc in snapshot.docs) {
        final data = doc.data();

        if (data.containsKey('savedCompleted')) {
          batch.update(doc.reference, {
            'completed': data['savedCompleted'] == true,
            'savedCompleted': FieldValue.delete(),
          });
        }
      }

      await batch.commit();

      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Checklist restored.')));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please sign in.')));
    }

    final items = FirebaseFirestore.instance
        .collection('users')
        .doc(ownerId ?? user.uid)
        .collection('trips')
        .doc(tripId)
        .collection(collectionName);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (collectionName == 'checklists' && role != 'viewer')
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'reset') {
                  resetChecklist(context, items);
                } else {
                  restoreChecklist(context, items);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'reset', child: Text('Reset Checklist')),
                PopupMenuItem(
                  value: 'restore',
                  child: Text('Restore Checklist'),
                ),
              ],
            ),
        ],
      ),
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
                          onChanged: role == 'viewer'
                              ? null
                              : (value) => updateItem(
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
                  subtitle: collectionName == 'checklists'
                      ? Text(
                          'Assigned to: ${data['assignedTo'] ?? 'Unassigned'}',
                        )
                      : null,
                  onTap: collectionName == 'checklists' && role != 'viewer'
                      ? () => assignItem(
                          context,
                          document.reference,
                          data['assignedTo']?.toString() ?? '',
                        )
                      : null,
                  trailing: role == 'viewer'
                      ? null
                      : IconButton(
                          tooltip: 'Delete',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => updateItem(
                            context,
                            () => document.reference.delete(),
                          ),
                        ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: role == 'viewer'
          ? null
          : FloatingActionButton(
              onPressed: () => addItem(context, items),
              child: const Icon(Icons.add),
            ),
    );
  }
}
