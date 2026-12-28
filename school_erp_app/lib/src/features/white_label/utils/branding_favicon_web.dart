import 'dart:html' as html;

import 'package:school_erp_app/src/features/white_label/utils/branding_asset_url.dart';

String? _lastHref;

/// Updates the browser tab icon from school branding (favicon or logo).
void syncBrandingFavicon({String? faviconUrl, String? logoUrl}) {
  final pick = faviconUrl?.trim().isNotEmpty == true ? faviconUrl!.trim() : logoUrl?.trim() ?? '';
  if (pick.isEmpty) return;
  final resolved = resolveBrandingAssetUrl(pick);
  if (resolved.isEmpty || resolved == _lastHref) return;
  _lastHref = resolved;
  html.document.querySelector('link[rel="icon"]')?.setAttribute('href', resolved);
}
