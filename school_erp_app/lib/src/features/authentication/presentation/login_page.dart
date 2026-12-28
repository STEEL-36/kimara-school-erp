import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/src/core/auth/auth_session.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/core/config/deployment_config.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/data/auth_error_message.dart';
import 'package:school_erp_app/src/features/authentication/data/auth_repository.dart';
import 'package:school_erp_app/src/features/authentication/presentation/login_hero_panel.dart';
import 'package:school_erp_app/src/features/authentication/presentation/sso_redirect.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';
import 'package:school_erp_app/src/shared/widgets/language_picker.dart';
import 'package:school_erp_app/src/shared/widgets/theme_mode_toggle.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

final FutureProvider<Map<String, dynamic>> ssoConfigProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  try {
    final dio = ref.read(baseDioProvider);
    final cfg = await dio.get<Map<String, dynamic>>('/api/v1/auth/sso/config');
    return cfg.data ?? const <String, dynamic>{};
  } catch (_) {
    return const <String, dynamic>{};
  }
});

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _mfaController = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;
  bool _mfaRequired = false;

  @override
  void initState() {
    super.initState();
    final code = Uri.base.queryParameters['code']?.trim() ?? '';
    if (code.isNotEmpty) {
      _completeSsoCallback(code);
    }
  }

  Future<void> _completeSsoCallback(String code) async {
    setState(() => _loading = true);
    try {
      final dio = ref.read(baseDioProvider);
      final res = await dio.post<Map<String, dynamic>>('/api/v1/auth/sso/callback', data: {'code': code});
      final data = res.data ?? const <String, dynamic>{};
      if (!data.containsKey('error') && data.containsKey('accessToken')) {
        final session = AuthSession.fromLoginResponse(data);
        await persistAuthSession(ref, session);
        if (mounted) {
          context.go(session.mustChangePassword ? '/change-password' : homeRouteForSession(session));
        }
      }
    } catch (_) {
      // Ignore invalid/expired callback code.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _signInWithSso(String authorizeUrl) {
    if (authorizeUrl.isEmpty) return;
    redirectToSsoUrl(authorizeUrl);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _mfaController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final dio = ref.read(baseDioProvider);
      await dio.get<Map<String, dynamic>>('/health/live');
      final authRepo = ref.read(authRepositoryProvider);
      final result = await authRepo.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        mfaCode: _mfaRequired ? _mfaController.text.trim() : null,
      );
      if (result['mfaRequired'] == true) {
        if (mounted) {
          setState(() => _mfaRequired = true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.mfaPrompt),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }
      if (result.containsKey('error')) {
        throw Exception(result['error']);
      }
      final session = AuthSession.fromLoginResponse(result);
      await persistAuthSession(ref, session);
      if (mounted) {
        context.go(session.mustChangePassword ? '/change-password' : homeRouteForSession(session));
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
    final isWide = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final ssoCfg = ref.watch(ssoConfigProvider).valueOrNull;
    final ssoAuthorizeUrl = (ssoCfg != null && ssoCfg['enabled'] == true) ? ssoCfg['authorizeUrl'] as String? : null;
    final ssoProviderName = '${ssoCfg?['providerName'] ?? 'Enterprise SSO'}';

    if (!isWide) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppSpacing.page,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerRight,
                      child: _LoginUtilityBar(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Center(
                      child: LoginHeroPanel(compact: true, logoHeight: 180),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _LoginFormCard(
                      child: _LoginForm(
                        formKey: _formKey,
                        emailController: _emailController,
                        passwordController: _passwordController,
                        mfaController: _mfaController,
                        mfaRequired: _mfaRequired,
                        obscurePassword: _obscurePassword,
                        loading: _loading,
                        centerHeader: true,
                        onTogglePassword: () => setState(() => _obscurePassword = !_obscurePassword),
                        onSubmit: _signIn,
                        ssoProviderName: ssoAuthorizeUrl == null ? null : ssoProviderName,
                        onSsoSignIn: ssoAuthorizeUrl == null ? null : () => _signInWithSso(ssoAuthorizeUrl),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          const Expanded(flex: 11, child: _LoginBrandPane()),
          Expanded(
            flex: 9,
            child: _LoginFormPane(
              formKey: _formKey,
              emailController: _emailController,
              passwordController: _passwordController,
              mfaController: _mfaController,
              mfaRequired: _mfaRequired,
              obscurePassword: _obscurePassword,
              loading: _loading,
              onTogglePassword: () => setState(() => _obscurePassword = !_obscurePassword),
              onSubmit: _signIn,
              ssoProviderName: ssoAuthorizeUrl == null ? null : ssoProviderName,
              onSsoSignIn: ssoAuthorizeUrl == null ? null : () => _signInWithSso(ssoAuthorizeUrl),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginBrandPane extends StatelessWidget {
  const _LoginBrandPane();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final deep = Color.lerp(primary, const Color(0xFF0F172A), 0.28) ?? primary;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, deep],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -72,
            right: -48,
            child: _LoginOrb(size: 220, opacity: 0.09),
          ),
          Positioned(
            bottom: -96,
            left: -64,
            child: _LoginOrb(size: 280, opacity: 0.07),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(56, 48, 56, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: LoginHeroPanel(
                        lightText: true,
                        logoHeight: 300,
                        maxContentWidth: 520,
                      ),
                    ),
                  ),
                  const _LoginUtilityBar(light: true, pill: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginOrb extends StatelessWidget {
  const _LoginOrb({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

class _LoginFormPane extends StatelessWidget {
  const _LoginFormPane({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.mfaController,
    required this.mfaRequired,
    required this.obscurePassword,
    required this.loading,
    required this.onTogglePassword,
    required this.onSubmit,
    this.ssoProviderName,
    this.onSsoSignIn,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController mfaController;
  final bool mfaRequired;
  final bool obscurePassword;
  final bool loading;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;
  final String? ssoProviderName;
  final VoidCallback? onSsoSignIn;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ColoredBox(
      color: scheme.surfaceContainerLowest,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerRight,
                    child: _LoginUtilityBar(pill: true),
                  ),
                  const SizedBox(height: 40),
                  _LoginFormCard(
                    child: _LoginForm(
                      formKey: formKey,
                      emailController: emailController,
                      passwordController: passwordController,
                      mfaController: mfaController,
                      mfaRequired: mfaRequired,
                      obscurePassword: obscurePassword,
                      loading: loading,
                      onTogglePassword: onTogglePassword,
                      onSubmit: onSubmit,
                      ssoProviderName: ssoProviderName,
                      onSsoSignIn: onSsoSignIn,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    DeploymentConfig.systemName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          letterSpacing: 0.2,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginFormCard extends StatelessWidget {
  const _LoginFormCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.07),
            blurRadius: 36,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
        child: child,
      ),
    );
  }
}

class _LoginUtilityBar extends StatelessWidget {
  const _LoginUtilityBar({this.light = false, this.pill = false});

  final bool light;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iconColor = light ? Colors.white.withValues(alpha: 0.9) : scheme.onSurfaceVariant;

    final bar = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LanguagePicker(compact: true, iconColor: iconColor),
        const SizedBox(width: 2),
        ThemeModeToggle(iconColor: iconColor),
      ],
    );

    if (!pill) return bar;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: light
            ? Colors.white.withValues(alpha: 0.12)
            : scheme.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: light
              ? Colors.white.withValues(alpha: 0.18)
              : scheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: bar,
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.mfaController,
    required this.mfaRequired,
    required this.obscurePassword,
    required this.loading,
    required this.onTogglePassword,
    required this.onSubmit,
    this.centerHeader = false,
    this.ssoProviderName,
    this.onSsoSignIn,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController mfaController;
  final bool mfaRequired;
  final bool obscurePassword;
  final bool loading;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;
  final bool centerHeader;
  final String? ssoProviderName;
  final VoidCallback? onSsoSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final fieldRadius = BorderRadius.circular(12);

    InputDecoration fieldDecoration({
      required String label,
      required IconData icon,
      Widget? suffix,
    }) {
      final fill = scheme.surfaceContainerHighest.withValues(alpha: 0.45);
      return InputDecoration(
        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        border: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      );
    }

    final headerAlign = centerHeader ? TextAlign.center : TextAlign.start;

    return Form(
      key: formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.signIn,
              textAlign: headerAlign,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.signInSubtitle,
              textAlign: headerAlign,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 28),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email, AutofillHints.username],
              validator: (v) => (v == null || v.trim().isEmpty) ? l10n.loginIdentifierRequired : null,
              decoration: fieldDecoration(
                label: l10n.loginIdentifier,
                icon: Icons.alternate_email_rounded,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: passwordController,
              obscureText: obscurePassword,
              textInputAction: mfaRequired ? TextInputAction.next : TextInputAction.done,
              onFieldSubmitted: (_) {
                if (!loading) onSubmit();
              },
              autofillHints: const [AutofillHints.password],
              validator: (v) => (v == null || v.isEmpty) ? l10n.passwordRequired : null,
              decoration: fieldDecoration(
                label: l10n.password,
                icon: Icons.lock_outline_rounded,
                suffix: IconButton(
                  onPressed: onTogglePassword,
                  icon: Icon(
                    obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                ),
              ),
            ),
            if (mfaRequired) ...[
              const SizedBox(height: 14),
              TextFormField(
                controller: mfaController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (!loading) onSubmit();
                },
                autofillHints: const [AutofillHints.oneTimeCode],
                validator: (v) => (v == null || v.trim().isEmpty) ? l10n.authenticatorCodeRequired : null,
                decoration: fieldDecoration(
                  label: l10n.authenticatorCode,
                  icon: Icons.shield_outlined,
                ),
              ),
            ],
            const SizedBox(height: 26),
            FilledButton(
              onPressed: loading ? null : onSubmit,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(mfaRequired ? l10n.verifyAndSignIn : l10n.continueButton),
            ),
            if (ssoProviderName != null && onSsoSignIn != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: loading ? null : onSsoSignIn,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.verified_user_outlined, size: 18),
                label: Text('Sign in with $ssoProviderName'),
              ),
            ],
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: loading ? null : () => context.go('/apply'),
                    icon: const Icon(Icons.app_registration_outlined, size: 18),
                    label: const Text('Apply Online'),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: loading ? null : () => context.go('/verify-document'),
                    icon: const Icon(Icons.qr_code_scanner_outlined, size: 18),
                    label: const Text('Verify Certificate'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
