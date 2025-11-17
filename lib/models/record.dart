class Record {
  final int id;
  final DateTime occurredAt;
  final int durationMinutes;
  final String note;
  final DateTime updatedAt;

  Record({
    required this.id,
    required this.occurredAt,
    required this.durationMinutes,
    required this.note,
    required this.updatedAt,
  });

  factory Record.fromJson(Map<String, dynamic> json) {
    return Record(
      id: (json['id'] as num?)?.toInt() ?? 0,
      occurredAt: json['occurredAt'] != null
          ? DateTime.parse(json['occurredAt'] as String)
          : DateTime.now(),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 1,
      note: (json['note'] as String?) ?? '',
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'occurredAt': occurredAt.toIso8601String(),
      'durationMinutes': durationMinutes,
      'note': note,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

