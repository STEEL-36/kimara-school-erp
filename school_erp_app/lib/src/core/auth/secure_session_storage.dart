import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_erp_app/src/core/auth/auth_session.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';

const _sessionKey = 'school_erp_session_v2';

class SecureSessionStorage {
  const SecureSessionStorage([this._storage]);

  final FlutterSecureStorage? _storage;

  FlutterSecureStorage get storage =>
      _storage ??
      const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
        webOptions: WebOptions(dbName: 'school_erp_secure'),
      );

  Future<void> save(AuthSession session) async {
    final encoded = jsonEncode(_toJson(session));
    if (kIsWeb && _storage == null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionKey, encoded);
      return;
    }
    await storage.write(key: _sessionKey, value: encoded);
  }

  Future<AuthSession?> read() async {
    String? raw;
    if (kIsWeb && _storage == null) {
      final prefs = await SharedPreferences.getInstance();
      raw = prefs.getString(_sessionKey);
    } else {
      raw = await storage.read(key: _sessionKey);
    }
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return _fromJson(map);
    } catch (_) {
      await clear();
      return null;
    }
  }

  Future<void> clear() async {
    if (kIsWeb && _storage == null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
      return;
    }
    await storage.delete(key: _sessionKey);
  }

  Future<String?> readRaw(String key) async {
    if (kIsWeb && _storage == null) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    }
    return storage.read(key: key);
  }

  Future<void> writeRaw(String key, String value) async {
    if (kIsWeb && _storage == null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
      return;
    }
    await storage.write(key: key, value: value);
  }

  Map<String, dynamic> _toJson(AuthSession session) => {
        'userId': session.userId,
        'email': session.email,
        'fullName': session.fullName,
        'roles': session.roles.map((r) => r.name).toList(),
        'accessToken': session.accessToken,
        'refreshToken': session.refreshToken,
        'institutionId': session.institutionId,
        'activeAcademicUnit': session.activeAcademicUnit,
        'activeSchoolId': session.activeSchoolId,
        'schoolIds': session.schoolIds,
        'activeRoleCode': session.activeRoleCode,
        'mustChangePassword': session.mustChangePassword,
        'extraModuleAccess': session.extraModuleAccess,
      };

  AuthSession _fromJson(Map<String, dynamic> map) {
    final roleNames = (map['roles'] as List<dynamic>? ?? []).map((e) => e.toString());
    final roles = roleNames.map(userRoleFromCode).whereType<UserRole>().toSet();
    final schoolIds = (map['schoolIds'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
    final institutionId = map['institutionId'] as String? ??
        map['activeSchoolId'] as String? ??
        (schoolIds.isNotEmpty ? schoolIds.first : '');
    return AuthSession(
      userId: map['userId'] as String? ?? '',
      email: map['email'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      roles: roles.isEmpty ? {UserRole.administration} : roles,
      accessToken: map['accessToken'] as String? ?? '',
      refreshToken: map['refreshToken'] as String? ?? '',
      institutionId: institutionId,
      activeAcademicUnit: map['activeAcademicUnit'] as String?,
      activeRoleCode: map['activeRoleCode'] as String? ?? roles.firstOrNull?.name ?? '',
      mustChangePassword: map['mustChangePassword'] as bool? ?? false,
      extraModuleAccess: extraModuleAccessForRoles(
        roles.isEmpty ? {UserRole.administration} : roles,
        (map['extraModuleAccess'] as List? ?? []).map((e) => e.toString()).where((e) => e.isNotEmpty).toList(),
      ),
    );
  }
}

final secureSessionStorageProvider = Provider<SecureSessionStorage>(
  (ref) => const SecureSessionStorage(),
);
