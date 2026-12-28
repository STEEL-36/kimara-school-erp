/// Mobile / splash theme extensions linked to [school_id].
class SchoolTheme {
  const SchoolTheme({
    required this.id,
    required this.schoolId,
    this.splashImageUrl = '',
    this.androidAppName = '',
    this.iosAppName = '',
    this.androidPackageId = '',
    this.iosBundleId = '',
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String schoolId;
  final String splashImageUrl;
  final String androidAppName;
  final String iosAppName;
  final String androidPackageId;
  final String iosBundleId;
  final String createdAt;
  final String? updatedAt;

  bool get hasSplash => splashImageUrl.trim().isNotEmpty;
  bool get hasMobileConfig =>
      androidAppName.isNotEmpty || iosAppName.isNotEmpty || androidPackageId.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'splashImageUrl': splashImageUrl,
        'splashScreen': splashImageUrl,
        'androidAppName': androidAppName,
        'iosAppName': iosAppName,
        'androidPackageId': androidPackageId,
        'iosBundleId': iosBundleId,
        'packageIdentifier': androidPackageId,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory SchoolTheme.fromJson(Map<String, dynamic> json) => SchoolTheme(
        id: json['id'] as String? ?? '',
        schoolId: json['schoolId'] as String? ?? '',
        splashImageUrl: json['splashImageUrl'] as String? ?? json['splashScreen'] as String? ?? '',
        androidAppName: json['androidAppName'] as String? ?? '',
        iosAppName: json['iosAppName'] as String? ?? '',
        androidPackageId: json['androidPackageId'] as String? ?? json['packageIdentifier'] as String? ?? '',
        iosBundleId: json['iosBundleId'] as String? ?? '',
        createdAt: json['createdAt'] as String? ?? DateTime.now().toUtc().toIso8601String(),
        updatedAt: json['updatedAt'] as String?,
      );

  SchoolTheme copyWith({
    String? splashImageUrl,
    String? androidAppName,
    String? iosAppName,
    String? androidPackageId,
    String? iosBundleId,
    String? updatedAt,
  }) {
    return SchoolTheme(
      id: id,
      schoolId: schoolId,
      splashImageUrl: splashImageUrl ?? this.splashImageUrl,
      androidAppName: androidAppName ?? this.androidAppName,
      iosAppName: iosAppName ?? this.iosAppName,
      androidPackageId: androidPackageId ?? this.androidPackageId,
      iosBundleId: iosBundleId ?? this.iosBundleId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
