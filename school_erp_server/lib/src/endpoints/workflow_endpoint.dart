import 'package:school_erp_server/src/workflows/workflow_engine.dart';

class WorkflowEndpoint {
  final _engine = WorkflowEngine();

  List<String> routeFor(WorkflowType type) {
    return _engine.stagesForType(type).map((e) => e.name).toList();
  }
}
