/// Lightweight JSON-serializable record for module list APIs.
class ErpRecord {
  const ErpRecord({required this.id, required this.fields});

  final String id;
  final Map<String, dynamic> fields;

  Map<String, dynamic> toJson() => {'id': id, ...fields};
}

class ModuleSummary {
  const ModuleSummary({
    required this.module,
    required this.title,
    required this.stats,
  });

  final String module;
  final String title;
  final Map<String, dynamic> stats;

  Map<String, dynamic> toJson() => {
        'module': module,
        'title': title,
        'stats': stats,
      };
}
