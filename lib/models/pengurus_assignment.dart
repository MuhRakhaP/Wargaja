class PengurusAssignment {
  final String id;
  final String userId;
  final String level; // 'RT' or 'RW'
  final String jabatan; // e.g. 'ketua_rt', 'admin_rt', 'bendahara_rt', 'ketua_rw', ...
  final String rw;
  final String? rt;
  final String status; // 'active' | 'inactive' | 'pending'
  final String? assignedBy;
  final dynamic assignedAt; // Timestamp or null
  final dynamic updatedAt;

  const PengurusAssignment({
    required this.id,
    required this.userId,
    required this.level,
    required this.jabatan,
    required this.rw,
    this.rt,
    required this.status,
    this.assignedBy,
    this.assignedAt,
    this.updatedAt,
  });

  bool get isActive => status.toLowerCase() == 'active';

  factory PengurusAssignment.fromMap(String id, Map<String, dynamic> map) {
    return PengurusAssignment(
      id: id,
      userId: (map['userId'] ?? '') as String,
      level: (map['level'] ?? '') as String,
      jabatan: (map['jabatan'] ?? '') as String,
      rw: (map['rw'] ?? '') as String,
      rt: map['rt'] as String?,
      status: (map['status'] ?? '') as String,
      assignedBy: map['assignedBy'] as String?,
      assignedAt: map['assignedAt'],
      updatedAt: map['updatedAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'level': level,
      'jabatan': jabatan,
      'rw': rw,
      'rt': rt,
      'status': status,
      'assignedBy': assignedBy,
      'assignedAt': assignedAt,
      'updatedAt': updatedAt,
    };
  }
}
