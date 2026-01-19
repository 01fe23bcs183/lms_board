/// Subject model - represents a subject (Math, Science, English, etc.)
class Subject {
  final int id;
  final int classId;
  final String name;
  final String? iconPath;
  final String? color;
  final int displayOrder;

  Subject({
    required this.id,
    required this.classId,
    required this.name,
    this.iconPath,
    this.color,
    this.displayOrder = 0,
  });

  factory Subject.fromMap(Map<String, dynamic> map) {
    return Subject(
      id: map['id'] as int,
      classId: map['class_id'] as int,
      name: map['name'] as String,
      iconPath: map['icon_path'] as String?,
      color: map['color'] as String?,
      displayOrder: map['display_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'class_id': classId,
      'name': name,
      'icon_path': iconPath,
      'color': color,
      'display_order': displayOrder,
    };
  }

  @override
  String toString() => 'Subject(id: $id, name: $name, classId: $classId)';
}
