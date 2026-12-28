import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
void main() {
  final repo = InMemoryUserRepository();
  repo.seedDevPlatformOwnerIfEmpty();
  final u = repo.findByEmail('owner@dello.tz');
  u.then((user) async {
    print('user: ${user?.email}');
    print('verify: ${await repo.verifyPassword(user!, "PlatformAdmin1!")}');
    print('verify wrong: ${await repo.verifyPassword(user, "wrong")}');
  });
}
