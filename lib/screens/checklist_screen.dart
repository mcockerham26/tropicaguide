import 'package:flutter/material.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final TextEditingController _taskController = TextEditingController();

  List<Map<String, dynamic>> tasks = [
    {"title": "Book Hotel", "completed": false},
    {"title": "Renew Passport", "completed": true},
  ];

  void addTask() {
    if (_taskController.text.trim().isEmpty) return;

    setState(() {
      tasks.add({"title": _taskController.text, "completed": false});
    });

    _taskController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trip Checklist")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    decoration: const InputDecoration(labelText: "Add Task"),
                  ),
                ),
                IconButton(onPressed: addTask, icon: const Icon(Icons.add)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                return CheckboxListTile(
                  title: Text(tasks[index]["title"]),
                  value: tasks[index]["completed"],
                  onChanged: (value) {
                    setState(() {
                      tasks[index]["completed"] = value;
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
