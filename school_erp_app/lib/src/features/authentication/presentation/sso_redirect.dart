import 'sso_redirect_stub.dart' if (dart.library.html) 'sso_redirect_web.dart';

bool redirectToSsoUrl(String url) => platformRedirectToSsoUrl(url);
