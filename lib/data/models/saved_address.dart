class SavedAddress {
  final String id, label, name, phone, governorate, address;
  const SavedAddress({required this.id, required this.label,
    required this.name, required this.phone, required this.governorate,
    required this.address});
  Map<String, dynamic> toJson() => {'id': id, 'label': label, 'name': name,
    'phone': phone, 'governorate': governorate, 'address': address};
  factory SavedAddress.fromJson(Map<String, dynamic> j) => SavedAddress(
    id: j['id'] as String, label: (j['label'] ?? '') as String,
    name: (j['name'] ?? '') as String, phone: (j['phone'] ?? '') as String,
    governorate: (j['governorate'] ?? '') as String,
    address: (j['address'] ?? '') as String);
}
