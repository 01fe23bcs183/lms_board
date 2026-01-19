/// Content type enumeration
enum ContentType {
  pdf,
  video,
  youtube,
  url;

  static ContentType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'pdf':
        return ContentType.pdf;
      case 'video':
        return ContentType.video;
      case 'youtube':
        return ContentType.youtube;
      case 'url':
        return ContentType.url;
      default:
        return ContentType.pdf;
    }
  }

  String get displayName {
    switch (this) {
      case ContentType.pdf:
        return 'PDF';
      case ContentType.video:
        return 'Video';
      case ContentType.youtube:
        return 'YouTube';
      case ContentType.url:
        return 'Web Link';
    }
  }

  String get icon {
    switch (this) {
      case ContentType.pdf:
        return '📄';
      case ContentType.video:
        return '🎬';
      case ContentType.youtube:
        return '▶️';
      case ContentType.url:
        return '🔗';
    }
  }
}

/// Content model - represents educational content (PDF, Video, URL, YouTube)
class Content {
  final int id;
  final int chapterId;
  final String title;
  final ContentType contentType;
  final String? filePath;
  final String? url;
  final String? thumbnailPath;
  final int? durationSeconds;
  final int displayOrder;

  Content({
    required this.id,
    required this.chapterId,
    required this.title,
    required this.contentType,
    this.filePath,
    this.url,
    this.thumbnailPath,
    this.durationSeconds,
    this.displayOrder = 0,
  });

  factory Content.fromMap(Map<String, dynamic> map) {
    return Content(
      id: map['id'] as int,
      chapterId: map['chapter_id'] as int,
      title: map['title'] as String,
      contentType: ContentType.fromString(map['content_type'] as String),
      filePath: map['file_path'] as String?,
      url: map['url'] as String?,
      thumbnailPath: map['thumbnail_path'] as String?,
      durationSeconds: map['duration_seconds'] as int?,
      displayOrder: map['display_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chapter_id': chapterId,
      'title': title,
      'content_type': contentType.name,
      'file_path': filePath,
      'url': url,
      'thumbnail_path': thumbnailPath,
      'duration_seconds': durationSeconds,
      'display_order': displayOrder,
    };
  }

  /// Get formatted duration string (e.g., "5:30")
  String? get formattedDuration {
    if (durationSeconds == null) return null;
    final minutes = durationSeconds! ~/ 60;
    final seconds = durationSeconds! % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  String toString() =>
      'Content(id: $id, title: $title, type: ${contentType.name})';
}
