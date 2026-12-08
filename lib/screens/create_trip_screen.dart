import 'package:flutter/material.dart';

class CreateTripScreen extends StatelessWidget {
  const CreateTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Trip")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: const [
            TextField(decoration: InputDecoration(labelText: "Trip Name")),
            SizedBox(height: 20),

            TextField(decoration: InputDecoration(labelText: "Destination")),
            SizedBox(height: 20),

            TextField(decoration: InputDecoration(labelText: "Budget")),
          ],
        ),
      ),
    );
  }
}
