/// Chapter model - represents a chapter within a subject
class Chapter {
  final int id;
  final int subjectId;
  final String name;
  final int chapterNumber;
  final String? description;

  Chapter({
    required this.id,
    required this.subjectId,
    required this.name,
    required this.chapterNumber,
    this.description,
  });

  factory Chapter.fromMap(Map<String, dynamic> map) {
    return Chapter(
      id: map['id'] as int,
      subjectId: map['subject_id'] as int,
      name: map['name'] as String,
      chapterNumber: map['chapter_number'] as int,
      description: map['description'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subject_id': subjectId,
      'name': name,
      'chapter_number': chapterNumber,
      'description': description,
    };
  }

  @override
  String toString() => 'Chapter(id: $id, name: $name, number: $chapterNumber)';
}
