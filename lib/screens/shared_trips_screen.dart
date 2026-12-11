import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'trip_details_screen.dart';

class SharedTripsScreen extends StatefulWidget {
  const SharedTripsScreen({super.key});

  @override
  State<SharedTripsScreen> createState() => _SharedTripsScreenState();
}

class _SharedTripsScreenState extends State<SharedTripsScreen> {
  final code = TextEditingController();
  bool joining = false;

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get shared => FirebaseFirestore
      .instance
      .collection('users')
      .doc(uid)
      .collection('sharedTrips');

  void message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> joinTrip() async {
    final parts = code.text.trim().split(':');

    if (parts.length != 2 ||
        parts.any((part) => part.isEmpty || part.contains('/'))) {
      message('Enter a valid invitation code.');
      return;
    }

    final ownerId = parts[0];
    final tripId = parts[1];

    if (ownerId == uid) {
      message('This trip already belongs to you.');
      return;
    }

    setState(() => joining = true);

    try {
      final trip = FirebaseFirestore.instance
          .collection('users')
          .doc(ownerId)
          .collection('trips')
          .doc(tripId);

      final membership = await trip
          .collection('members')
          .doc(uid)
          .get(const GetOptions(source: Source.server));

      if (!membership.exists) {
        message('You have not been invited to this trip.');
        return;
      }

      final role = membership.data()?['role'];

      if (role != 'editor' && role != 'viewer') {
        message('Invalid membership permissions.');
        return;
      }

      final document = await trip.get(const GetOptions(source: Source.server));

      if (!document.exists) {
        message('This trip is unavailable.');
        return;
      }

      await shared.doc('${ownerId}_$tripId').set({
        'ownerId': ownerId,
        'tripId': tripId,
        'joinedAt': FieldValue.serverTimestamp(),
      });

      code.clear();
      message('Shared trip added successfully.');
    } catch (_) {
      message(
        'Unable to join. Check your invitation '
        'and internet connection.',
      );
    } finally {
      if (mounted) {
        setState(() => joining = false);
      }
    }
  }

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared Trips')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Your traveler ID'),
              subtitle: SelectableText(uid),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: uid));
                  message('Traveler ID copied.');
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: code,
            decoration: const InputDecoration(
              labelText: 'Trip invitation code',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: joining ? null : joinTrip,
            icon: const Icon(Icons.group_add),
            label: Text(joining ? 'Joining...' : 'Join Trip'),
          ),
          const SizedBox(height: 24),
          const Text(
            'Trips Shared With Me',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: shared.snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Text('Unable to load shared trips.');
              }

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs;

              if (docs.isEmpty) {
                return const Text(
                  'No shared trips yet. Enter an invitation code.',
                );
              }

              return Column(
                children: docs.map((entry) {
                  final data = entry.data();
                  final ownerId = data['ownerId'] as String;
                  final tripId = data['tripId'] as String;

                  final trip = FirebaseFirestore.instance
                      .collection('users')
                      .doc(ownerId)
                      .collection('trips')
                      .doc(tripId);

                  return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: trip.collection('members').doc(uid).snapshots(),
                    builder: (context, membership) {
                      final role = membership.data?.data()?['role'];

                      if (membership.hasError ||
                          (membership.hasData &&
                              role != 'editor' &&
                              role != 'viewer')) {
                        return Card(
                          child: ListTile(
                            title: const Text('Access unavailable'),
                            subtitle: const Text(
                              'Invitation removed or trip deleted.',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => entry.reference.delete(),
                            ),
                          ),
                        );
                      }

                      if (!membership.hasData) {
                        return const LinearProgressIndicator();
                      }

                      return StreamBuilder<
                        DocumentSnapshot<Map<String, dynamic>>
                      >(
                        stream: trip.snapshots(),
                        builder: (context, document) {
                          if (document.hasError) {
                            return const Text('Shared trip unavailable.');
                          }

                          if (!document.hasData) {
                            return const LinearProgressIndicator();
                          }

                          final tripData = document.data!.data();

                          if (tripData == null) {
                            return const Text('Trip deleted.');
                          }

                          final title =
                              tripData['title']?.toString() ?? 'Shared Trip';

                          return Card(
                            child: ListTile(
                              leading: const Icon(
                                Icons.groups,
                                color: Colors.teal,
                              ),
                              title: Text(title),
                              subtitle: Text(
                                '${tripData['destination']}'
                                ' | Role: $role',
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TripDetailsScreen(
                                      tripTitle: title,
                                      tripId: tripId,
                                      ownerId: ownerId,
                                      role: role as String,
                                    ),
                                  ),
                                );
                              },
                              trailing: IconButton(
                                tooltip: 'Remove from my list',
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => entry.reference.delete(),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
