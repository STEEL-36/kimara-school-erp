import 'dart:io';

import 'package:bcrypt/bcrypt.dart';

/// Prints a bcrypt hash only (for scripts).
/// Usage: dart run tool/hash_password.dart "your-password"
void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/hash_password.dart <password>');
    exit(1);
  }
  stdout.writeln(BCrypt.hashpw(args.join(' '), BCrypt.gensalt()));
}
