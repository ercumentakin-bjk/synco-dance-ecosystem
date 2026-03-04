class Lesson {
  final String id;
  final String title;
  final String? videoUrl;
  final int? durationSeconds;
  final bool isPreview;
  final int order;

  Lesson({
    required this.id,
    required this.title,
    this.videoUrl,
    this.durationSeconds,
    required this.isPreview,
    required this.order,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'],
      title: json['title'],
      videoUrl: json['video_url'] ?? json['stream_url'], // Support stream payload if needed
      durationSeconds: json['duration_seconds'],
      isPreview: json['is_preview'] ?? false,
      order: json['order'] ?? 0,
    );
  }
}

class CourseSection {
  final String id;
  final String title;
  final int order;
  final List<Lesson> lessons;

  CourseSection({
    required this.id,
    required this.title,
    required this.order,
    this.lessons = const [],
  });

  factory CourseSection.fromJson(Map<String, dynamic> json) {
    var rawLessons = json['lessons'] as List? ?? [];
    return CourseSection(
      id: json['id'],
      title: json['title'],
      order: json['order'] ?? 0,
      lessons: rawLessons.map((l) => Lesson.fromJson(l)).toList(),
    );
  }
}

class Course {
  final String id;
  final String title;
  final String description;
  final double price;
  final String? thumbnailUrl;
  final bool isPublished;
  final List<CourseSection> sections;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.thumbnailUrl,
    required this.isPublished,
    this.sections = const [],
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    var rawSections = json['sections'] as List? ?? [];
    return Course(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      price: json['price'] != null ? double.parse(json['price'].toString()) : 0.0,
      thumbnailUrl: json['thumbnail_url'],
      isPublished: json['is_published'] ?? false,
      sections: rawSections.map((s) => CourseSection.fromJson(s)).toList(),
    );
  }
}
