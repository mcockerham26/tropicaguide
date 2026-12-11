import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ItineraryScreen extends StatefulWidget {
  final String tripId;
  final String? ownerId;
  final String role;

  const ItineraryScreen({
    super.key,
    this.ownerId,
    this.role = 'owner',
    required this.tripId,
  });

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  CollectionReference<Map<String, dynamic>> get items => FirebaseFirestore
      .instance
      .collection('users')
      .doc(widget.ownerId ?? FirebaseAuth.instance.currentUser!.uid)
      .collection('trips')
      .doc(widget.tripId)
      .collection('itinerary');

  String formatDate(DateTime date) => '${date.month}/${date.day}/${date.year}';

  String formatTime(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    return '${hour % 12 == 0 ? 12 : hour % 12}:'
        '${minute.toString().padLeft(2, '0')} '
        '${hour >= 12 ? 'PM' : 'AM'}';
  }

  void message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> editActivity({
    DocumentSnapshot<Map<String, dynamic>>? existing,
  }) async {
    final data = existing?.data() ?? {};
    final name = TextEditingController(text: data['name'] ?? '');
    final location = TextEditingController(text: data['location'] ?? '');
    final cost = TextEditingController(text: (data['cost'] ?? 0).toString());

    DateTime date = (data['date'] as Timestamp?)?.toDate() ?? DateTime.now();

    int start = (data['start'] as num?)?.toInt() ?? 540;
    int end = (data['end'] as num?)?.toInt() ?? 600;

    String? error;
    bool saving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) {
          return AlertDialog(
            title: Text(existing == null ? 'Add Activity' : 'Edit Activity'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(
                      labelText: 'Activity name',
                    ),
                  ),
                  TextField(
                    controller: location,
                    decoration: const InputDecoration(labelText: 'Location'),
                  ),
                  TextField(
                    controller: cost,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Estimated cost (\$)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text(formatDate(date)),
                    onTap: saving
                        ? null
                        : () async {
                            final selected = await showDatePicker(
                              context: context,
                              initialDate: date,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (selected != null) {
                              refresh(() => date = selected);
                            }
                          },
                  ),
                  ListTile(
                    leading: const Icon(Icons.schedule),
                    title: Text('Start: ${formatTime(start)}'),
                    onTap: saving
                        ? null
                        : () async {
                            final selected = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(
                                hour: start ~/ 60,
                                minute: start % 60,
                              ),
                            );
                            if (selected != null) {
                              refresh(() {
                                start = selected.hour * 60 + selected.minute;
                              });
                            }
                          },
                  ),
                  ListTile(
                    leading: const Icon(Icons.schedule),
                    title: Text('End: ${formatTime(end)}'),
                    onTap: saving
                        ? null
                        : () async {
                            final selected = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(
                                hour: end ~/ 60,
                                minute: end % 60,
                              ),
                            );
                            if (selected != null) {
                              refresh(() {
                                end = selected.hour * 60 + selected.minute;
                              });
                            }
                          },
                  ),
                  if (error != null)
                    Text(error!, style: const TextStyle(color: Colors.red)),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: saving
                    ? null
                    : () async {
                        final price = double.tryParse(cost.text.trim());

                        if (name.text.trim().isEmpty ||
                            price == null ||
                            !price.isFinite ||
                            price < 0 ||
                            end <= start) {
                          refresh(() {
                            error =
                                'Enter a name, valid cost, and '
                                'an end time after the start time.';
                          });
                          return;
                        }

                        refresh(() {
                          saving = true;
                          error = null;
                        });

                        try {
                          final snapshot = await items.get();

                          for (final doc in snapshot.docs) {
                            if (doc.id == existing?.id) continue;

                            final other = doc.data();
                            final otherDate = (other['date'] as Timestamp?)
                                ?.toDate();

                            if (otherDate == null) continue;

                            final sameDay =
                                otherDate.year == date.year &&
                                otherDate.month == date.month &&
                                otherDate.day == date.day;

                            final otherStart =
                                (other['start'] as num?)?.toInt() ?? 0;
                            final otherEnd =
                                (other['end'] as num?)?.toInt() ?? 0;

                            if (sameDay &&
                                start < otherEnd &&
                                end > otherStart) {
                              refresh(() {
                                saving = false;
                                error =
                                    'Scheduling conflict with '
                                    '${other['name']}. Choose another time.';
                              });
                              return;
                            }
                          }

                          final values = <String, dynamic>{
                            'name': name.text.trim(),
                            'location': location.text.trim(),
                            'cost': price,
                            'date': Timestamp.fromDate(
                              DateTime(date.year, date.month, date.day),
                            ),
                            'start': start,
                            'end': end,
                            'updatedAt': FieldValue.serverTimestamp(),
                          };

                          if (existing == null) {
                            values['createdAt'] = FieldValue.serverTimestamp();
                            values['order'] =
                                DateTime.now().millisecondsSinceEpoch;
                            await items.add(values);
                          } else {
                            await FirebaseFirestore.instance.runTransaction((
                              transaction,
                            ) async {
                              final latest = await transaction.get(
                                existing.reference,
                              );

                              if (!latest.exists) {
                                throw StateError(
                                  'This activity was deleted by another traveler.',
                                );
                              }

                              if (latest.data()?['updatedAt'] !=
                                  data['updatedAt']) {
                                throw StateError(
                                  'Another traveler changed this activity. '
                                  'Cancel and reopen it before editing.',
                                );
                              }

                              transaction.update(existing.reference, values);
                            });
                          }

                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }
                        } catch (e) {
                          if (dialogContext.mounted) {
                            refresh(() {
                              saving = false;
                              error = 'Unable to save: $e';
                            });
                          }
                        }
                      },
                child: Text(saving ? 'Saving...' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> reorder(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    int oldIndex,
    int newIndex,
  ) async {
    if (newIndex > oldIndex) newIndex--;

    final updated = [...docs];
    final moved = updated.removeAt(oldIndex);
    updated.insert(newIndex, moved);

    final batch = FirebaseFirestore.instance.batch();

    for (int i = 0; i < updated.length; i++) {
      batch.update(updated[i].reference, {'order': i});
    }

    try {
      await batch.commit();
    } catch (e) {
      message('Unable to reorder: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trip Itinerary')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: items.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = [...snapshot.data!.docs];

          docs.sort((a, b) {
            final first = (a.data()['order'] as num?) ?? 0;
            final second = (b.data()['order'] as num?) ?? 0;
            final comparison = first.compareTo(second);
            return comparison == 0 ? a.id.compareTo(b.id) : comparison;
          });

          final total = docs.fold<double>(
            0,
            (sum, doc) => sum + ((doc.data()['cost'] as num?) ?? 0),
          );

          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  leading: const Icon(Icons.payments),
                  title: Text('Estimated total: \$${total.toStringAsFixed(2)}'),
                  subtitle: Text('${docs.length} activities'),
                ),
              ),
              if (docs.isEmpty)
                const Expanded(
                  child: Center(child: Text('Tap + to plan an activity.')),
                )
              else
                Expanded(
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.all(12),
                    buildDefaultDragHandles: false,
                    itemCount: docs.length,
                    onReorder: (oldIndex, newIndex) {
                      if (widget.role != 'viewer') {
                        reorder(docs, oldIndex, newIndex);
                      }
                    },
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data();
                      final date = (data['date'] as Timestamp?)?.toDate();

                      final start = (data['start'] as num?)?.toInt() ?? 540;
                      final end = (data['end'] as num?)?.toInt() ?? 600;

                      return Card(
                        key: ValueKey(doc.id),
                        child: ListTile(
                          leading: widget.role == 'viewer'
                              ? const Icon(Icons.event)
                              : ReorderableDragStartListener(
                                  index: index,
                                  child: const Icon(Icons.drag_handle),
                                ),
                          title: Text(data['name'] ?? ''),
                          subtitle: Text(
                            '${date == null ? "Set activity date" : formatDate(date)}\n'
                            '${formatTime(start)} - ${formatTime(end)}\n'
                            '${data['location'] ?? ""}\n'
                            '\$${((data['cost'] as num?) ?? 0).toStringAsFixed(2)}',
                          ),
                          isThreeLine: true,
                          onTap: widget.role == 'viewer'
                              ? null
                              : () => editActivity(existing: doc),
                          trailing: widget.role == 'viewer'
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () async {
                                    try {
                                      await doc.reference.delete();
                                    } catch (e) {
                                      message('Unable to delete: $e');
                                    }
                                  },
                                ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: widget.role == 'viewer'
          ? null
          : FloatingActionButton(
              onPressed: () => editActivity(),
              child: const Icon(Icons.add),
            ),
    );
  }
}
