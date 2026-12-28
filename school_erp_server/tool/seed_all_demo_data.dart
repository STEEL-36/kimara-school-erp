import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/services/demo_data_seed_service.dart';

/// Seeds mock data for all ERP roles (academics, finance, HR, discipline, boarding, etc.).
/// Usage: dart run tool/seed_all_demo_data.dart
Future<void> main() async {
  final env = DotEnv(includePlatformEnvironment: true)..load(['.env']);
  if ((env['USE_MYSQL_REPOSITORIES'] ?? Platform.environment['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() != 'true') {
    stderr.writeln('Set USE_MYSQL_REPOSITORIES=true in school_erp_server/.env');
    exit(1);
  }

  stdout.writeln('==> Seeding comprehensive demo data for all roles...');
  await DemoDataSeedService(env: env).run();
  stdout.writeln('');
  stdout.writeln('Done. Mock data loaded for:');
  stdout.writeln('  LOWER: Standard III students, marks, report cards, attendance');
  stdout.writeln('  SECONDARY: Form II (run seed_report_card_demo if missing)');
  stdout.writeln('  Discipline, boarding, health, security, transport, kitchen');
  stdout.writeln('  Printing, secretary, finance invoices, HR staff, parent links (sibling families only)');
  stdout.writeln('');
  stdout.writeln('Login: http://localhost:8090  Password: DemoPass1!');
}
