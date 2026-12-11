import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final name = TextEditingController();
  final destination = TextEditingController();
  final preferences = TextEditingController();
  final budget = TextEditingController();

  bool loading = true;
  bool saving = false;
  String? loadError;

  User get user => FirebaseAuth.instance.currentUser!;

  DocumentReference<Map<String, dynamic>> get profile =>
      FirebaseFirestore.instance.collection('users').doc(user.uid);

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final snapshot = await profile.get();
      final data = snapshot.data() ?? {};

      name.text = data['name']?.toString() ?? '';
      destination.text = data['favoriteDestination']?.toString() ?? '';
      preferences.text = data['preferences']?.toString() ?? '';
      budget.text = data['preferredBudget']?.toString() ?? '';
      loadError = null;
    } catch (_) {
      loadError = 'Unable to load profile. Check your connection.';
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> saveProfile() async {
    final amount = double.tryParse(budget.text.trim());

    if (budget.text.trim().isNotEmpty &&
        (amount == null || !amount.isFinite || amount < 0)) {
      message('Enter a valid budget.');
      return;
    }

    setState(() => saving = true);

    try {
      await profile.set({
        'name': name.text.trim(),
        'favoriteDestination': destination.text.trim(),
        'preferences': preferences.text.trim(),
        'preferredBudget': amount ?? 0,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      message('Profile saved successfully.');
    } catch (e) {
      message('Unable to save profile: $e');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  Widget field(
    TextEditingController controller,
    String label, {
    bool numeric = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    name.dispose();
    destination.dispose();
    preferences.dispose();
    budget.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : loadError != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(loadError!),
                  TextButton(
                    onPressed: () {
                      setState(() => loading = true);
                      loadProfile();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Icon(Icons.account_circle, size: 90, color: Colors.teal),
                Center(child: Text(user.email ?? '')),
                const SizedBox(height: 20),
                Card(
                  child: ListTile(
                    title: const Text('Traveler ID'),
                    subtitle: SelectableText(user.uid),
                    trailing: IconButton(
                      icon: const Icon(Icons.copy),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: user.uid));
                        message('Traveler ID copied.');
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                field(name, 'Full Name'),
                field(destination, 'Favorite Destination'),
                field(preferences, 'Travel Preferences'),
                field(budget, 'Preferred Budget', numeric: true),
                ElevatedButton.icon(
                  onPressed: saving ? null : saveProfile,
                  icon: const Icon(Icons.save),
                  label: Text(saving ? 'Saving...' : 'Save Profile'),
                ),
              ],
            ),
    );
  }
}
