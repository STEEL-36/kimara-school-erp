import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/white_label/providers/white_label_provider.dart';
import 'package:school_erp_app/src/features/white_label/utils/branding_favicon.dart';

/// Favicon follows a custom-domain school tenant only — not LAN/platform chrome.
class BrandingFaviconListener extends ConsumerWidget {
  const BrandingFaviconListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = ref.watch(tenantHostnameProvider);
    if (host != null) {
      final branding = ref.watch(schoolBrandingProvider);
      syncBrandingFavicon(faviconUrl: branding?.faviconUrl, logoUrl: branding?.logoUrl);
    }
    return child;
  }
}
