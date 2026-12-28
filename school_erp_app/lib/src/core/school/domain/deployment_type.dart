/// Future white-label deployment tiers (automation not implemented yet).
enum DeploymentType {
  shared('SHARED', 'Shared infrastructure'),
  dedicatedDatabase('DEDICATED_DATABASE', 'Dedicated database'),
  dedicatedServer('DEDICATED_SERVER', 'Dedicated server');

  const DeploymentType(this.code, this.label);

  final String code;
  final String label;

  static DeploymentType? fromCode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final normalized = raw.toUpperCase().replaceAll('-', '_');
    for (final value in DeploymentType.values) {
      if (value.code == normalized) return value;
    }
    return null;
  }
}
