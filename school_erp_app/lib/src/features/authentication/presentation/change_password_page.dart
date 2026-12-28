import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/features/authentication/data/auth_error_message.dart';
import 'package:school_erp_app/src/features/authentication/data/auth_repository.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  String? _policyHint;

  @override
  void initState() {
    super.initState();
    _loadPolicy();
  }

  Future<void> _loadPolicy() async {
    try {
      final policy = await ref.read(authRepositoryProvider).passwordPolicy();
      if (mounted) {
        setState(() => _policyHint = policy['description'] as String?);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _current.dispose();
    _newPassword.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final result = await ref.read(authRepositoryProvider).changePassword(
            currentPassword: _current.text,
            newPassword: _newPassword.text,
          );
      if (result.containsKey('error')) {
        throw Exception(result['error']);
      }
      final session = ref.read(authSessionProvider);
      if (session != null) {
        await persistAuthSession(ref, session.copyWith(mustChangePassword: false));
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.passwordUpdatedContinueUsingApp)),
        );
        final updated = ref.read(authSessionProvider);
        if (updated != null) context.go(homeRouteForSession(updated));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authErrorMessage(e)), behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.setNewPassword)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: AppSpacing.page,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.temporaryPasswordChangePrompt,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (_policyHint != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(_policyHint!, style: Theme.of(context).textTheme.bodySmall),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    TextFormField(
                      controller: _current,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l10n.currentTemporaryPassword,
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? l10n.required : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextFormField(
                      controller: _newPassword,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l10n.newPassword,
                        prefixIcon: Icon(Icons.lock_reset_outlined),
                      ),
                      validator: (v) => (v == null || v.length < 8) ? l10n.passwordAtLeastEightChars : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextFormField(
                      controller: _confirm,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l10n.confirmNewPassword,
                        prefixIcon: Icon(Icons.lock_reset_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return l10n.required;
                        if (v != _newPassword.text) return l10n.passwordsDoNotMatch;
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      child: _loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(l10n.updatePassword),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
