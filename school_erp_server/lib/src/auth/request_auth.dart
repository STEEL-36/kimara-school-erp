import 'dart:io';

import 'package:school_erp_server/src/auth/jwt_service.dart';
import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';

class RequestAuth {
  const RequestAuth({required this.user, required this.primaryRole});
  final AuthUser user;
  final ErpRole primaryRole;

  String get userId => user.id;
  List<ErpRole> get roles => user.roleCodes.map(_parseRole).whereType<ErpRole>().toList();
}

ErpRole? _parseRole(String code) {
  for (final r in ErpRole.values) {
    if (r.name == code) return r;
  }
  return null;
}

Future<RequestAuth?> resolveRequestAuth(
  HttpRequest request,
  JwtService jwt,
  UserRepository users,
) async {
  final header = request.headers.value(HttpHeaders.authorizationHeader);
  if (header == null || !header.startsWith('Bearer ')) return null;
  final token = header.substring(7).trim();
  final verified = jwt.verify(token);
  if (verified == null) return null;
  final user = await users.findById(verified.userId);
  if (user == null || !user.isActive) return null;
  final roles = user.roleCodes.map(_parseRole).whereType<ErpRole>().toList();
  if (roles.isEmpty) return null;
  return RequestAuth(user: user, primaryRole: roles.first);
}
