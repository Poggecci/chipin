import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

Future<void> saveFile(
  Uint8List bytes,
  String filename, {
  required String mimeType,
  required bool share,
}) async {
  final file = web.File(
    <JSAny>[bytes.toJS].toJS,
    filename,
    web.FilePropertyBag(type: mimeType),
  );
  if (share) {
    try {
      final data = web.ShareData(files: <web.File>[file].toJS, title: filename);
      if (web.window.navigator.canShare(data)) {
        await web.window.navigator.share(data).toDart;
        return;
      }
    } catch (error) {
      if (error.toString().contains('AbortError')) return;
      // Desktop browsers commonly lack support for file attachments in Web Share.
    }
  }

  final url = web.URL.createObjectURL(file);
  final link = web.HTMLAnchorElement()
    ..href = url
    ..download = filename;
  web.document.body?.append(link);
  link.click();
  link.remove();
  Timer(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
}
