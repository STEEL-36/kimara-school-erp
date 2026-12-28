import 'dart:io';

import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:school_erp_server/src/tenant/tenant_resolver.dart';

typedef ResolveTenant = Future<TenantContext?> Function(HttpRequest request);

typedef WriteJson = void Function(HttpResponse response, int statusCode, Map<String, dynamic> payload);

ResolveTenant createResolveTenant(TenantResolver resolver) => resolver.resolve;
