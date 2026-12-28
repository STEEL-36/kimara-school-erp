class ModuleTabConfig {
  const ModuleTabConfig({
    required this.label,
    required this.endpoint,
    required this.columns,
    this.fieldKeys,
  });

  final String label;
  final String endpoint;
  final List<String> columns;
  /// Map column order to JSON field keys. If null, uses [columns] lowercased with spaces removed.
  final List<String>? fieldKeys;
}

class ModuleHubConfig {
  const ModuleHubConfig({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.summaryEndpoint,
    required this.tabs,
    this.statLabels,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String summaryEndpoint;
  final List<ModuleTabConfig> tabs;
  /// Keys inside summary `stats` map for KPI row (max 4).
  final List<String>? statLabels;
}
