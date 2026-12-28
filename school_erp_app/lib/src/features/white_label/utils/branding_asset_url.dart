import 'package:school_erp_app/src/config/env/app_env.dart';

String resolveBrandingAssetUrl(String? url) {
  final raw = url?.trim() ?? '';
  if (raw.isEmpty) return '';
  if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
  return AppEnv.resolveApiPath(raw);
}
