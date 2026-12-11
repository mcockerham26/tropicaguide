import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/trip_ai.dart';

class AISuggestionsScreen extends StatefulWidget {
  final String tripId;
  final String? ownerId;
  final String role;

  const AISuggestionsScreen({
    super.key,
    this.ownerId,
    this.role = 'owner',
    required this.tripId,
  });

  @override
  State<AISuggestionsScreen> createState() => _AISuggestionsScreenState();
}

class _AISuggestionsScreenState extends State<AISuggestionsScreen> {
  final budget = TextEditingController(text: '150');
  final hours = TextEditingController(text: '5');

  final preferences = <String>{'Adventure', 'Food'};

  Map<String, dynamic>? result;
  Map<String, dynamic>? baseline;

  bool loading = true;
  bool saving = false;
  String? error;

  DocumentReference<Map<String, dynamic>> get trip => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.ownerId ?? FirebaseAuth.instance.currentUser!.uid)
      .collection('trips')
      .doc(widget.tripId);

  @override
  void initState() {
    super.initState();
    loadBudget();
  }

  Future<void> loadBudget() async {
    try {
      final document = await trip.get();
      final itinerary = await trip.collection('itinerary').get();

      final spent = itinerary.docs.fold<double>(
        0,
        (sum, doc) => sum + ((doc.data()['cost'] as num?) ?? 0),
      );

      final total = (document.data()?['budget'] as num?) ?? 0;

      final remaining = total - spent;

      if (mounted) {
        setState(() {
          budget.text = remaining > 0 ? remaining.toStringAsFixed(2) : '0';
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          budget.text = '0';
          loading = false;
          error =
              'Trip data unavailable. '
              'Using a conservative zero-budget fallback.';
        });
      }
    }
  }

  void generate() {
    final amount = double.tryParse(budget.text) ?? -1;
    final availableHours = double.tryParse(hours.text) ?? 0;

    final minutes =
        availableHours.isFinite && availableHours > 0 && availableHours <= 168
        ? (availableHours * 60).round()
        : 0;

    setState(() {
      result = TripAI.recommend(
        budget: amount,
        minutes: minutes,
        preferences: preferences.toList(),
      );

      baseline = TripAI.recommend(
        budget: amount,
        minutes: minutes,
        preferences: preferences.toList(),
        baseline: true,
      );
    });
  }

  Future<void> saveSuggestions() async {
    if (result == null || saving || widget.role == 'viewer') return;

    setState(() => saving = true);

    try {
      final batch = FirebaseFirestore.instance.batch();
      final activities = result!['activities'] as List;

      for (final activity in activities) {
        final ref = trip.collection('itinerary').doc();

        batch.set(ref, {
          'name': activity['name'],
          'category': activity['category'],
          'cost': activity['cost'],
          'location': 'Confirm local availability',
          'start': 540,
          'end': 540 + (activity['minutes'] as int),
          'source': 'AI recommendation',
          'order': DateTime.now().millisecondsSinceEpoch,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Suggestions saved. Assign dates and '
              'times in your itinerary.',
            ),
          ),
        );
        await loadBudget();
        if (mounted) {
          setState(() {
            result = null;
            baseline = null;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Unable to save: $e')));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    budget.dispose();
    hours.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Trip Suggestions')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Smart Trip Planner',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Recommendations based on budget, '
                  'available time and traveler preferences.',
                ),
                if (error != null) Text(error!),
                const SizedBox(height: 16),
                TextField(
                  controller: budget,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Available budget (\$)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hours,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Available hours',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Traveler preferences'),
                Wrap(
                  spacing: 8,
                  children:
                      [
                        'Adventure',
                        'Outdoor',
                        'Culture',
                        'Food',
                        'Shopping',
                      ].map((category) {
                        return FilterChip(
                          label: Text(category),
                          selected: preferences.contains(category),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                preferences.add(category);
                              } else {
                                preferences.remove(category);
                              }
                            });
                          },
                        );
                      }).toList(),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: saving ? null : generate,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Generate Suggestions'),
                ),
                if (result != null) ...[
                  const SizedBox(height: 20),
                  if (result!['fallback'] == true)
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.info_outline),
                        title: Text('Fallback mode'),
                        subtitle: Text(
                          'Missing or invalid inputs. '
                          'Using safe local recommendations.',
                        ),
                      ),
                    ),
                  const Text(
                    'Recommended Activities',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  if ((result!['activities'] as List).isEmpty)
                    const Text('No activities fit these constraints.'),
                  ...(result!['activities'] as List).map(
                    (activity) => Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.auto_awesome,
                          color: Colors.teal,
                        ),
                        title: Text(activity['name']),
                        subtitle: Text(
                          '${activity['category']} • '
                          '${activity['minutes']} minutes',
                        ),
                        trailing: Text('\$${activity['cost']}'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'AI vs. Baseline Evaluation',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  DataTable(
                    columnSpacing: 16,
                    columns: const [
                      DataColumn(label: Text('Metric')),
                      DataColumn(label: Text('AI')),
                      DataColumn(label: Text('Baseline')),
                    ],
                    rows: [
                      DataRow(
                        cells: [
                          const DataCell(Text('Cost')),
                          DataCell(Text('\$${result!['cost']}')),
                          DataCell(Text('\$${baseline!['cost']}')),
                        ],
                      ),
                      DataRow(
                        cells: [
                          const DataCell(Text('Minutes')),
                          DataCell(Text('${result!['minutes']}')),
                          DataCell(Text('${baseline!['minutes']}')),
                        ],
                      ),
                      DataRow(
                        cells: [
                          const DataCell(Text('Coverage')),
                          DataCell(
                            Text('${result!['coverage'].toStringAsFixed(0)}%'),
                          ),
                          DataCell(
                            Text(
                              '${baseline!['coverage'].toStringAsFixed(0)}%',
                            ),
                          ),
                        ],
                      ),
                      DataRow(
                        cells: [
                          const DataCell(Text('Feasible')),
                          DataCell(Text(result!['feasible'] ? 'Yes' : 'No')),
                          DataCell(Text(baseline!['feasible'] ? 'Yes' : 'No')),
                        ],
                      ),
                    ],
                  ),
                  const Text(
                    'AI prioritizes preferences while '
                    'respecting budget and time. '
                    'The baseline selects activities '
                    'in catalog order.',
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed:
                        widget.role == 'viewer' ||
                            saving ||
                            (result!['activities'] as List).isEmpty
                        ? null
                        : saveSuggestions,
                    child: Text(saving ? 'Saving...' : 'Add to Itinerary'),
                  ),
                ],
                const SizedBox(height: 12),
                const Text(
                  'Local recommendation model. Sample activities '
                  'and estimated prices. No personal data is '
                  'sent to an external AI service.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
    );
  }
}
