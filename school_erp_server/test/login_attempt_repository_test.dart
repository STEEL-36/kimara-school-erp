import 'package:school_erp_server/src/repositories/login_attempt_repository.dart';
import 'package:test/test.dart';

void main() {
  test('locks after threshold failures', () async {
    final repo = InMemoryLoginAttemptRepository();
    const key = 'user@example.com|127.0.0.1';

    for (var i = 0; i < 4; i++) {
      final status = await repo.registerFailure(key);
      expect(status.isLocked, isFalse);
    }
    final locked = await repo.registerFailure(key);
    expect(locked.isLocked, isTrue);
    expect(locked.retryAfterSeconds, greaterThan(0));

    await repo.clear(key);
    final cleared = await repo.status(key);
    expect(cleared.isLocked, isFalse);
    expect(cleared.failureCount, 0);
  });
}
