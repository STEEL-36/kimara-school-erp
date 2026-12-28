import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Legacy settings route — redirects to school admin console.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.go('/settings');
    });
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
