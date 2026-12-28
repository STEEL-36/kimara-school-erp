import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/auth_session.dart';
import 'package:school_erp_app/src/core/auth/secure_session_storage.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/features/authentication/data/auth_repository.dart';

final authSessionProvider = StateProvider<AuthSession?>((ref) => null);

bool _isJwtNearExpiry(String token) {
  try {
    final parts = token.split('.');
    if (parts.length != 3) return true;
    final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
    if (payload is! Map) return true;
    final exp = payload['exp'];
    if (exp is! num) return true;
    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return exp.toInt() <= nowSec + 60;
  } catch (_) {
    return true;
  }
}

final sessionRestoreProvider = FutureProvider<void>((ref) async {
  AuthSession? stored;
  try {
    stored = await ref
        .read(secureSessionStorageProvider)
        .read()
        .timeout(const Duration(seconds: kIsWeb ? 2 : 6));
  } on TimeoutException {
    stored = null;
  }
  if (stored == null) return;

  final filtered = stored.copyWith(
    extraModuleAccess: extraModuleAccessForRoles(stored.roles, stored.extraModuleAccess),
  );

  if (filtered.accessToken.isNotEmpty && !_isJwtNearExpiry(filtered.accessToken)) {
    ref.read(authSessionProvider.notifier).state = filtered;
    return;
  }

  if (filtered.refreshToken.isNotEmpty) {
    try {
      final tokens = await ref
          .read(authRepositoryProvider)
          .refresh(refreshToken: filtered.refreshToken)
          .timeout(const Duration(seconds: 8));
      final access = tokens['accessToken'] as String? ?? '';
      if (access.isNotEmpty) {
        final refreshed = AuthSession.fromLoginResponse(tokens, roles: filtered.roles).copyWith(
          extraModuleAccess: extraModuleAccessForRoles(
            filtered.roles,
            (tokens['extraModuleAccess'] as List?)?.map((e) => e.toString()).toList() ?? filtered.extraModuleAccess,
          ),
        );
        ref.read(authSessionProvider.notifier).state = refreshed;
        await ref.read(secureSessionStorageProvider).save(refreshed);
        return;
      }
    } catch (_) {
      await ref.read(secureSessionStorageProvider).clear();
      return;
    }
  }

  if (filtered.accessToken.isEmpty) {
    await ref.read(secureSessionStorageProvider).clear();
    return;
  }

  ref.read(authSessionProvider.notifier).state = filtered;
});

Future<void> persistAuthSession(WidgetRef ref, AuthSession session) async {
  ref.read(authSessionProvider.notifier).state = session;
  await ref.read(secureSessionStorageProvider).save(session);
}

Future<void> clearAuthSession(WidgetRef ref) async {
  ref.read(authSessionProvider.notifier).state = null;
  await ref.read(secureSessionStorageProvider).clear();
}

Future<void> signOutSession(WidgetRef ref) async {
  final session = ref.read(authSessionProvider);
  if (session != null) {
    try {
      await ref.read(authRepositoryProvider).logout(refreshToken: session.refreshToken);
    } catch (_) {}
  }
  await clearAuthSession(ref);
}
