import 'package:flutter/material.dart';

class PackingListScreen extends StatefulWidget {
  const PackingListScreen({super.key});

  @override
  State<PackingListScreen> createState() => _PackingListScreenState();
}

class _PackingListScreenState extends State<PackingListScreen> {
  final TextEditingController _itemController = TextEditingController();

  List<Map<String, dynamic>> items = [
    {"item": "Sunscreen", "packed": false},
    {"item": "Phone Charger", "packed": true},
    {"item": "Swimsuit", "packed": false},
  ];

  void addItem() {
    if (_itemController.text.trim().isEmpty) return;

    setState(() {
      items.add({"item": _itemController.text, "packed": false});
    });

    _itemController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Packing List")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _itemController,
                    decoration: const InputDecoration(labelText: "Add Item"),
                  ),
                ),
                IconButton(onPressed: addItem, icon: const Icon(Icons.add)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                return CheckboxListTile(
                  title: Text(items[index]["item"]),
                  value: items[index]["packed"],
                  onChanged: (value) {
                    setState(() {
                      items[index]["packed"] = value ?? false;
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
