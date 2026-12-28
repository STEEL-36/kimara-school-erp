import 'dart:io';

/// Serve an existing `build/web` folder (release bundle) without recompiling.
Future<void> main(List<String> args) async {
  final port = int.tryParse(args.isNotEmpty ? args[0] : '7357') ?? 7357;
  final webDir = Directory('build/web');
  if (!webDir.existsSync()) {
    stderr.writeln('Missing build/web. Run: flutter build web --release');
    exit(1);
  }

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('Serving ${webDir.absolute.path} at http://127.0.0.1:$port');

  await for (final request in server) {
    try {
      var segment = request.uri.path;
      if (segment.endsWith('/')) segment += 'index.html';
      if (segment == '/') segment = '/index.html';

      final relative = segment.startsWith('/') ? segment.substring(1) : segment;
      final file = File('${webDir.path}${Platform.pathSeparator}${relative.replaceAll('/', Platform.pathSeparator)}');

      if (await file.exists()) {
        _setContentType(request.response, file.path);
        await request.response.addStream(file.openRead());
      } else if (_isStaticAsset(relative)) {
        request.response.statusCode = HttpStatus.notFound;
        request.response.write('Not found: $segment');
      } else {
        final index = File('${webDir.path}${Platform.pathSeparator}index.html');
        request.response.headers.contentType = ContentType.html;
        await request.response.addStream(index.openRead());
      }
    } catch (e) {
      request.response.statusCode = HttpStatus.internalServerError;
      request.response.write('Error: $e');
    } finally {
      await request.response.close();
    }
  }
}

bool _isStaticAsset(String relative) {
  final lower = relative.toLowerCase();
  return lower.endsWith('.js') ||
      lower.endsWith('.wasm') ||
      lower.endsWith('.json') ||
      lower.endsWith('.png') ||
      lower.endsWith('.ico') ||
      lower.endsWith('.css') ||
      lower.endsWith('.map');
}

void _setContentType(HttpResponse response, String path) {
  final lower = path.toLowerCase();
  if (lower.endsWith('.html')) {
    response.headers.contentType = ContentType.html;
  } else if (lower.endsWith('.js')) {
    response.headers.contentType = ContentType('application', 'javascript');
  } else if (lower.endsWith('.json')) {
    response.headers.contentType = ContentType.json;
  } else if (lower.endsWith('.wasm')) {
    response.headers.contentType = ContentType('application', 'wasm');
  } else if (lower.endsWith('.png')) {
    response.headers.contentType = ContentType('image', 'png');
  } else if (lower.endsWith('.ico')) {
    response.headers.contentType = ContentType('image', 'x-icon');
  }
}
