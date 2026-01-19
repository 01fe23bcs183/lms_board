/// Board authorization model
class BoardAuth {
  final int? id;
  final int? customerId;
  final String boardId;
  final String? boardName;
  final DateTime? authorizedAt;

  BoardAuth({
    this.id,
    this.customerId,
    required this.boardId,
    this.boardName,
    this.authorizedAt,
  });

  factory BoardAuth.fromMap(Map<String, dynamic> map) {
    return BoardAuth(
      id: map['id'] as int?,
      customerId: map['customer_id'] as int?,
      boardId: map['board_id'] as String,
      boardName: map['board_name'] as String?,
      authorizedAt: map['authorized_at'] != null
          ? DateTime.parse(map['authorized_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'customer_id': customerId,
      'board_id': boardId,
      'board_name': boardName,
      'authorized_at':
          authorizedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  /// Convert to license allowed board format
  Map<String, dynamic> toLicenseMap() {
    return {
      'board_id': boardId,
      'name': boardName,
      'added_on':
          authorizedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  BoardAuth copyWith({
    int? id,
    int? customerId,
    String? boardId,
    String? boardName,
    DateTime? authorizedAt,
  }) {
    return BoardAuth(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      boardId: boardId ?? this.boardId,
      boardName: boardName ?? this.boardName,
      authorizedAt: authorizedAt ?? this.authorizedAt,
    );
  }
}
