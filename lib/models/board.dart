/// Board model - represents an education board (STATE, CBSE, ICSE)
class Board {
  final int id;
  final String name;
  final String code;
  final String? iconPath;
  final int displayOrder;

  Board({
    required this.id,
    required this.name,
    required this.code,
    this.iconPath,
    this.displayOrder = 0,
  });

  factory Board.fromMap(Map<String, dynamic> map) {
    return Board(
      id: map['id'] as int,
      name: map['name'] as String,
      code: map['code'] as String,
      iconPath: map['icon_path'] as String?,
      displayOrder: map['display_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'icon_path': iconPath,
      'display_order': displayOrder,
    };
  }

  @override
  String toString() => 'Board(id: $id, name: $name, code: $code)';
}
