class PasswordPolicyResult {
  const PasswordPolicyResult({required this.valid, required this.errors});
  final bool valid;
  final List<String> errors;
}

class PasswordPolicy {
  static const minLength = 8;
  static const requireUppercase = true;
  static const requireLowercase = true;
  static const requireDigit = true;

  static Map<String, dynamic> rulesJson() => {
        'minLength': minLength,
        'requireUppercase': requireUppercase,
        'requireLowercase': requireLowercase,
        'requireDigit': requireDigit,
        'description':
            'At least $minLength characters with uppercase, lowercase, and a number.',
      };

  static PasswordPolicyResult validate(String password) {
    final errors = <String>[];
    if (password.length < minLength) {
      errors.add('Password must be at least $minLength characters.');
    }
    if (requireUppercase && !password.contains(RegExp(r'[A-Z]'))) {
      errors.add('Include at least one uppercase letter.');
    }
    if (requireLowercase && !password.contains(RegExp(r'[a-z]'))) {
      errors.add('Include at least one lowercase letter.');
    }
    if (requireDigit && !password.contains(RegExp(r'[0-9]'))) {
      errors.add('Include at least one number.');
    }
    return PasswordPolicyResult(valid: errors.isEmpty, errors: errors);
  }
}
