/// ClassModel - represents a grade/class (1st, 2nd, 3rd... 12th)
/// Named ClassModel to avoid conflict with Dart's built-in Class
class ClassModel {
  final int id;
  final int mediumId;
  final String name;
  final int gradeNumber;
  final int displayOrder;

  ClassModel({
    required this.id,
    required this.mediumId,
    required this.name,
    required this.gradeNumber,
    this.displayOrder = 0,
  });

  factory ClassModel.fromMap(Map<String, dynamic> map) {
    return ClassModel(
      id: map['id'] as int,
      mediumId: map['medium_id'] as int,
      name: map['name'] as String,
      gradeNumber: map['grade_number'] as int,
      displayOrder: map['display_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medium_id': mediumId,
      'name': name,
      'grade_number': gradeNumber,
      'display_order': displayOrder,
    };
  }

  @override
  String toString() => 'ClassModel(id: $id, name: $name, grade: $gradeNumber)';
}
