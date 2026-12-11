class PackingItem {
  final String itemName;
  bool packed;

  PackingItem({required this.itemName, this.packed = false});

  factory PackingItem.fromMap(Map<String, dynamic> map) {
    return PackingItem(
      itemName: map['itemName'] ?? '',
      packed: map['packed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {'itemName': itemName, 'packed': packed};
  }
}
