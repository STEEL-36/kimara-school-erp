import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/white_label/providers/white_label_provider.dart';
import 'package:school_erp_app/src/shared/widgets/branded_school_logo.dart';

/// Restores persisted session from secure storage before showing the app shell.
class SessionBootstrap extends ConsumerWidget {
  const SessionBootstrap({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Web: never block first paint — session restore runs in the background.
    if (kIsWeb) {
      ref.watch(sessionRestoreProvider);
      return child;
    }

    final tenant = ref.watch(tenantBootstrapProvider);
    final restore = ref.watch(sessionRestoreProvider);

    if (tenant.isLoading || restore.isLoading) {
      return Material(
        color: const Color(0xFFF4F5F7),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandedSchoolLogo(size: 56, showName: true),
                const SizedBox(height: 24),
                const CircularProgressIndicator(),
                const SizedBox(height: 20),
                Text(
                  'Starting School ERP…',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Restoring your session',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Never block the app on bootstrap failures — show login/shell instead.
    return child;
  }
}
