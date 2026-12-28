import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class PasswordPolicyRules {
  const PasswordPolicyRules({
    required this.minLength,
    required this.requireUppercase,
    required this.requireLowercase,
    required this.requireDigit,
    required this.description,
  });

  final int minLength;
  final bool requireUppercase;
  final bool requireLowercase;
  final bool requireDigit;
  final String description;

  static const fallback = PasswordPolicyRules(
    minLength: 8,
    requireUppercase: true,
    requireLowercase: true,
    requireDigit: true,
    description: 'At least 8 characters with uppercase, lowercase, and a number.',
  );

  factory PasswordPolicyRules.fromJson(Map<String, dynamic> json) {
    return PasswordPolicyRules(
      minLength: json['minLength'] as int? ?? 8,
      requireUppercase: json['requireUppercase'] as bool? ?? true,
      requireLowercase: json['requireLowercase'] as bool? ?? true,
      requireDigit: json['requireDigit'] as bool? ?? true,
      description: json['description'] as String? ?? fallback.description,
    );
  }

  List<String> validate(String password) {
    final errors = <String>[];
    if (password.length < minLength) {
      errors.add('At least $minLength characters.');
    }
    if (requireUppercase && !password.contains(RegExp(r'[A-Z]'))) {
      errors.add('One uppercase letter.');
    }
    if (requireLowercase && !password.contains(RegExp(r'[a-z]'))) {
      errors.add('One lowercase letter.');
    }
    if (requireDigit && !password.contains(RegExp(r'[0-9]'))) {
      errors.add('One number.');
    }
    return errors;
  }
}

class PasswordPolicyRepository {
  const PasswordPolicyRepository(this._dio);
  final Dio _dio;

  Future<PasswordPolicyRules> fetchRules() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/v1/auth/password-policy');
      return PasswordPolicyRules.fromJson(response.data ?? {});
    } catch (_) {
      return PasswordPolicyRules.fallback;
    }
  }
}

final passwordPolicyRepositoryProvider = Provider<PasswordPolicyRepository>(
  (ref) => PasswordPolicyRepository(ref.watch(baseDioProvider)),
);

final passwordPolicyRulesProvider = FutureProvider<PasswordPolicyRules>(
  (ref) => ref.watch(passwordPolicyRepositoryProvider).fetchRules(),
);
