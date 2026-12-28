import 'package:school_erp_server/src/models/automation_models.dart';

typedef AutomationEventHandler = Future<List<Map<String, dynamic>>> Function({
  required String schoolId,
  required AutomationTrigger trigger,
  Map<String, dynamic> context,
});

/// Cross-module event bus for real-time automation triggers.
class AutomationEventBus {
  static AutomationEventHandler? _handler;

  static void register(AutomationEventHandler handler) => _handler = handler;

  static Future<List<Map<String, dynamic>>> emit({
    required String schoolId,
    required AutomationTrigger trigger,
    Map<String, dynamic> context = const {},
    String? sourceModule,
  }) async {
    final handler = _handler;
    if (handler == null) return [];
    return handler(
      schoolId: schoolId,
      trigger: trigger,
      context: {
        ...context,
        if (sourceModule != null) 'sourceModule': sourceModule,
      },
    );
  }
}
