import 'package:school_erp_server/src/models/deployment_type.dart';

class SchoolDeployment {
  const SchoolDeployment({
    required this.id,
    required this.schoolId,
    required this.deploymentType,
    this.serverName = '',
    this.serverIp = '',
    this.databaseName = '',
    this.databaseHost = '',
    this.storageProvider = 'shared',
    this.active = true,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String schoolId;
  final DeploymentType deploymentType;
  final String serverName;
  final String serverIp;
  final String databaseName;
  final String databaseHost;
  final String storageProvider;
  final bool active;
  final String createdAt;
  final String? updatedAt;

  bool get isShared => deploymentType == DeploymentType.shared;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'deploymentType': deploymentType.code,
        'deploymentTypeLabel': deploymentType.label,
        'serverName': serverName,
        'serverIp': serverIp,
        'databaseName': databaseName,
        'databaseHost': databaseHost,
        'storageProvider': storageProvider,
        'active': active,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory SchoolDeployment.fromJson(Map<String, dynamic> json) {
    final type = DeploymentType.fromCode(json['deploymentType'] as String?) ?? DeploymentType.shared;
    return SchoolDeployment(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      deploymentType: type,
      serverName: json['serverName'] as String? ?? '',
      serverIp: json['serverIp'] as String? ?? '',
      databaseName: json['databaseName'] as String? ?? '',
      databaseHost: json['databaseHost'] as String? ?? '',
      storageProvider: json['storageProvider'] as String? ?? 'shared',
      active: json['active'] as bool? ?? true,
      createdAt: json['createdAt'] as String? ?? DateTime.now().toUtc().toIso8601String(),
      updatedAt: json['updatedAt'] as String?,
    );
  }

  SchoolDeployment copyWith({
    DeploymentType? deploymentType,
    String? serverName,
    String? serverIp,
    String? databaseName,
    String? databaseHost,
    String? storageProvider,
    bool? active,
    String? updatedAt,
  }) {
    return SchoolDeployment(
      id: id,
      schoolId: schoolId,
      deploymentType: deploymentType ?? this.deploymentType,
      serverName: serverName ?? this.serverName,
      serverIp: serverIp ?? this.serverIp,
      databaseName: databaseName ?? this.databaseName,
      databaseHost: databaseHost ?? this.databaseHost,
      storageProvider: storageProvider ?? this.storageProvider,
      active: active ?? this.active,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
