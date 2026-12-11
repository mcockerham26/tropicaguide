import '../services/firebase_services.dart';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreateTripScreen extends StatefulWidget {
  final String? tripId;
  final Map<String, dynamic>? initialData;

  const CreateTripScreen({super.key, this.tripId, this.initialData});

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final destinationController = TextEditingController();
  final budgetController = TextEditingController();

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    final data = widget.initialData;

    if (data != null) {
      titleController.text = data['title']?.toString() ?? '';
      destinationController.text = data['destination']?.toString() ?? '';
      budgetController.text = data['budget']?.toString() ?? '';
    }
  }

  Future<void> saveTrip() async {
    if (!formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() => isSaving = true);

    try {
      final trips = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('trips');

      final data = {
        'title': titleController.text.trim(),
        'destination': destinationController.text.trim(),
        'budget': double.parse(budgetController.text.trim()),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (widget.tripId == null) {
        await trips.add({...data, 'createdAt': FieldValue.serverTimestamp()});
      } else {
        await trips.doc(widget.tripId).update(data);
      }

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Unable to save trip: $e')));
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    destinationController.dispose();
    budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tripId == null ? 'Create Trip' : 'Edit Trip'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(Icons.flight_takeoff, size: 80, color: Colors.teal),
            const SizedBox(height: 25),
            TextFormField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Trip Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a trip name'
                  : null,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: destinationController,
              decoration: const InputDecoration(
                labelText: 'Destination',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a destination'
                  : null,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: budgetController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Budget',
                prefixText: '\$',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final amount = double.tryParse(value?.trim() ?? '');

                if (amount == null || !amount.isFinite || amount < 0) {
                  return 'Enter a valid budget';
                }

                return null;
              },
            ),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              onPressed: isSaving ? null : saveTrip,
              icon: const Icon(Icons.save),
              label: Text(isSaving ? 'Saving...' : 'Save Trip'),
            ),
          ],
        ),
      ),
    );
  }
}
