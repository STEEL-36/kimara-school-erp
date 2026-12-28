import 'dart:math';

/// Request / correlation identifiers for observability.
abstract final class RequestContext {
  static final _random = Random.secure();

  static String newId() {
    final ts = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final suffix = List.generate(6, (_) => _random.nextInt(36).toRadixString(36)).join();
    return '$ts-$suffix';
  }
}
