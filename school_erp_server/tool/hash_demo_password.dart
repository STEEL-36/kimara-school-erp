import 'dart:io';

import 'package:bcrypt/bcrypt.dart';

/// Generate bcrypt hash for the users table.
/// Usage: dart run tool/hash_demo_password.dart [your-password]
void main(List<String> args) {
  final password = args.isNotEmpty ? args.join(' ') : 'ChangeMeNow1!';
  final hash = BCrypt.hashpw(password, BCrypt.gensalt());
  print('Password: $password');
  print('Bcrypt hash (paste into create-admin.example.sql):');
  print(hash);
  if (args.isEmpty) {
    stderr.writeln('');
    stderr.writeln('Tip: pass your password: dart run tool/hash_demo_password.dart "MySecurePass1"');
  }
}
