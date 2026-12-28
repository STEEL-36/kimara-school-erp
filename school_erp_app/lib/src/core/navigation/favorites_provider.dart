import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/secure_session_storage.dart';

const _favoritesKey = 'sis_favorite_routes_v1';

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<String>>((ref) {
  return FavoritesNotifier(ref.watch(secureSessionStorageProvider));
});

class FavoritesNotifier extends StateNotifier<List<String>> {
  FavoritesNotifier(this._storage) : super(const []) {
    _load();
  }

  final SecureSessionStorage _storage;

  Future<void> _load() async {
    final raw = await _storage.readRaw(_favoritesKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = (jsonDecode(raw) as List<dynamic>).map((e) => e.toString()).toList();
      state = list;
    } catch (_) {}
  }

  Future<void> _persist() async {
    await _storage.writeRaw(_favoritesKey, jsonEncode(state));
  }

  bool isFavorite(String route) => state.contains(route);

  Future<void> toggle(String route) async {
    if (state.contains(route)) {
      state = [...state]..remove(route);
    } else {
      state = [...state, route];
    }
    await _persist();
  }
}
