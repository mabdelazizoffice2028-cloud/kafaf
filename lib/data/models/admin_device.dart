/// Trusted admin device record (Supabase-ready).
class AdminDevice {
  String id, adminId, installId, name, status;
  DateTime createdAt, lastSeenAt;
  DateTime? trustedUntil;
  AdminDevice({
    required this.id,
    required this.adminId,
    required this.installId,
    required this.name,
    this.status = 'active',
    DateTime? createdAt,
    DateTime? lastSeenAt,
    this.trustedUntil,
  }) : createdAt = createdAt ?? DateTime.now(),
       lastSeenAt = lastSeenAt ?? DateTime.now();
  bool get blocked => status == 'blocked';
  bool get revoked => status == 'revoked';
  bool get trusted =>
      status == 'active' &&
      trustedUntil != null &&
      DateTime.now().isBefore(trustedUntil!);
  Map<String, dynamic> toJson() => {
    'id': id,
    'adminId': adminId,
    'installId': installId,
    'name': name,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
    'lastSeenAt': lastSeenAt.toIso8601String(),
    'trustedUntil': trustedUntil?.toIso8601String(),
  };
  factory AdminDevice.fromJson(Map<String, dynamic> j) => AdminDevice(
    id: '${j['id']}',
    adminId: '${j['adminId'] ?? ''}',
    installId: '${j['installId'] ?? ''}',
    name: '${j['name'] ?? ''}',
    status: '${j['status'] ?? 'active'}',
    createdAt: DateTime.tryParse('${j['createdAt'] ?? ''}'),
    lastSeenAt: DateTime.tryParse('${j['lastSeenAt'] ?? ''}'),
    trustedUntil: DateTime.tryParse('${j['trustedUntil'] ?? ''}'),
  );
}
