import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/services/multi_school_bootstrap_service.dart';

/// One-shot: create Kimara lower + secondary schools and migrate sch-1 data.
/// Usage: dart run tool/multi_school_bootstrap.dart
Future<void> main(List<String> args) async {
  final env = DotEnv(includePlatformEnvironment: true)..load();
  if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() != 'true') {
    stderr.writeln('Set USE_MYSQL_REPOSITORIES=true in school_erp_server/.env');
    exit(1);
  }
  await MultiSchoolBootstrapService(env: env).run();
  stdout.writeln('Multi-school bootstrap complete.');
}
