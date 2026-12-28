import 'dart:async';
import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/server.dart';

Future<void> main() async {
  final env = DotEnv(includePlatformEnvironment: true)..load();
  final server = SchoolErpServer.fromEnv(env);
  await server.start();
  stdout.writeln('School ERP server started on ${server.host}:${server.port}');

  Future<void> shutdown(ProcessSignal signal) async {
    stdout.writeln('Received ${signal.name}; shutting down gracefully...');
    await server.stop();
    exit(0);
  }

  ProcessSignal.sigint.watch().listen((s) => unawaited(shutdown(s)));
  if (!Platform.isWindows) {
    ProcessSignal.sigterm.watch().listen((s) => unawaited(shutdown(s)));
  }
}
