class AcademicAnnouncement {
  const AcademicAnnouncement({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.channels,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String category;
  final List<String> channels;
  final String status;
  final String createdAt;

  factory AcademicAnnouncement.fromJson(Map<String, dynamic> json) => AcademicAnnouncement(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        category: json['category'] as String? ?? 'GENERAL',
        channels: (json['channels'] as List<dynamic>? ?? []).cast<String>(),
        status: json['status'] as String? ?? 'DRAFT',
        createdAt: json['createdAt'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'body': body,
        'category': category,
        'channels': channels,
      };
}

abstract final class AnnouncementCategory {
  static const labels = {
    'GENERAL': 'General announcement',
    'EXAM_SCHEDULE': 'Exam schedule',
    'RESULTS': 'Results notice',
    'PROMOTION': 'Promotion notice',
  };
}
