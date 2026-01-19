/// Medium model - represents a language/medium (Kannada, English, Hindi)
class Medium {
  final int id;
  final int boardId;
  final String name;
  final String code;
  final int displayOrder;

  Medium({
    required this.id,
    required this.boardId,
    required this.name,
    required this.code,
    this.displayOrder = 0,
  });

  factory Medium.fromMap(Map<String, dynamic> map) {
    return Medium(
      id: map['id'] as int,
      boardId: map['board_id'] as int,
      name: map['name'] as String,
      code: map['code'] as String,
      displayOrder: map['display_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'board_id': boardId,
      'name': name,
      'code': code,
      'display_order': displayOrder,
    };
  }

  @override
  String toString() => 'Medium(id: $id, name: $name, boardId: $boardId)';
}
