import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InviteScreen extends StatefulWidget {
  final String tripId;

  const InviteScreen({super.key, required this.tripId});

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  final travelerId = TextEditingController();
  String role = 'editor';
  bool saving = false;

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get members => FirebaseFirestore
      .instance
      .collection('users')
      .doc(uid)
      .collection('trips')
      .doc(widget.tripId)
      .collection('members');

  void message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    message('Copied to clipboard.');
  }

  Future<void> invite() async {
    final id = travelerId.text.trim();

    if (id.isEmpty || id == uid || id.contains('/')) {
      message('Enter another traveler’s valid user ID.');
      return;
    }

    setState(() => saving = true);

    try {
      await members.doc(id).set({
        'role': role,
        'invitedAt': FieldValue.serverTimestamp(),
      });

      travelerId.clear();
      message('Traveler access granted.');
    } catch (e) {
      message('Unable to invite traveler: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  @override
  void dispose() {
    travelerId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invite Travelers')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Share Your Trip',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              title: const Text('Your traveler ID'),
              subtitle: SelectableText(uid),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () => copyText(uid),
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Trip invitation code'),
              subtitle: SelectableText('$uid:${widget.tripId}'),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () => copyText('$uid:${widget.tripId}'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Enter the registered traveler’s ID, '
            'select their permission, and grant access. '
            'Then share the trip invitation code with them.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: travelerId,
            decoration: const InputDecoration(
              labelText: 'Traveler user ID',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: role,
            decoration: const InputDecoration(
              labelText: 'Permission',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'editor',
                child: Text('Editor — view and edit items'),
              ),
              DropdownMenuItem(
                value: 'viewer',
                child: Text('Viewer — read only'),
              ),
            ],
            onChanged: saving
                ? null
                : (value) {
                    setState(() => role = value ?? 'viewer');
                  },
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: saving ? null : invite,
            icon: const Icon(Icons.person_add),
            label: Text(saving ? 'Saving...' : 'Grant Access'),
          ),
          const SizedBox(height: 24),
          const Text(
            'Trip Members',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: members.snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text('Unable to load members: ${snapshot.error}');
              }

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs;

              if (docs.isEmpty) {
                return const Text('No invited travelers yet.');
              }

              return Column(
                children: docs.map((doc) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(doc.id),
                      subtitle: Text('Role: ${doc.data()['role']}'),
                      trailing: IconButton(
                        tooltip: 'Remove access',
                        icon: const Icon(Icons.person_remove),
                        onPressed: () async {
                          try {
                            await doc.reference.delete();
                            message('Traveler access removed.');
                          } catch (e) {
                            message('Unable to remove: $e');
                          }
                        },
                      ),
                    ),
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
