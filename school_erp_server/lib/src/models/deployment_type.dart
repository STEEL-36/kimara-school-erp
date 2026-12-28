/// How a school tenant is hosted on the platform.
/// Core tiers: [shared], [dedicatedDatabase], [dedicatedServer].
/// [fullyDedicated] reserved for future VPS automation.
enum DeploymentType {
  shared('SHARED', 'Shared infrastructure'),
  dedicatedDatabase('DEDICATED_DATABASE', 'Dedicated database'),
  dedicatedServer('DEDICATED_SERVER', 'Dedicated server'),
  fullyDedicated('FULLY_DEDICATED', 'Fully dedicated');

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

  /// Next tier for migration without data loss.
  DeploymentType? get upgradeTarget => switch (this) {
        DeploymentType.shared => DeploymentType.dedicatedDatabase,
        DeploymentType.dedicatedDatabase => DeploymentType.dedicatedServer,
        DeploymentType.dedicatedServer => DeploymentType.fullyDedicated,
        DeploymentType.fullyDedicated => null,
      };
}
