import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'group_transfer.dart';

Future<Uint8List?> pickGroupFile() async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = '.txt,text/plain'
    ..style.display = 'none';
  final selection = Completer<web.File?>();
  input.addEventListener(
    'change',
    (web.Event _) {
      selection.complete(input.files?.item(0));
    }.toJS,
  );
  input.addEventListener(
    'cancel',
    (web.Event _) {
      selection.complete(null);
    }.toJS,
  );
  web.document.body?.append(input);
  try {
    input.click();
    final file = await selection.future;
    if (file == null) return null;
    if (file.size > maxGroupFileBytes) {
      throw const FormatException('This group file is too large.');
    }
    return (await file.arrayBuffer().toDart).toDart.asUint8List();
  } finally {
    input.remove();
  }
}
