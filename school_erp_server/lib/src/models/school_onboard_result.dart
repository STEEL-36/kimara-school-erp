import 'package:school_erp_server/src/models/school_runtime_config.dart';

class SchoolOnboardResult {
  const SchoolOnboardResult({
    required this.config,
    this.schoolAdmin,
  });

  final SchoolRuntimeConfig config;
  final Map<String, dynamic>? schoolAdmin;

  Map<String, dynamic> toJson() => {
        ...config.toJson(),
        if (schoolAdmin != null) 'schoolAdmin': schoolAdmin,
      };
}
