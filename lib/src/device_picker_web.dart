import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math';

import 'package:web/web.dart' as web;

extension type _Contacts(JSObject _) implements JSObject {
  external JSPromise<JSArray<_Contact>> select(JSArray<JSString> properties);
}

extension type _Contact(JSObject _) implements JSObject {
  external JSArray<JSString> get name;
}

bool get canPickContacts => web.window.navigator.has('contacts');

Future<String?> pickContactName() async {
  final contacts = web.window.navigator.getProperty<_Contacts?>(
    'contacts'.toJS,
  );
  if (contacts == null) return null;
  final selected = await contacts.select(['name'.toJS].toJS).toDart;
  return selected.toDart.firstOrNull?.name.toDart.firstOrNull?.toDart;
}

Future<String?> pickGroupPhoto({bool camera = false}) =>
    _pickPhoto(camera: camera, maxDim: 1200, quality: 0.83);

Future<String?> pickReceiptPhoto({bool camera = false}) =>
    _pickPhoto(camera: camera, maxDim: 2200, quality: 0.88);

Future<String?> _pickPhoto({
  required bool camera,
  required double maxDim,
  required double quality,
}) async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*'
    ..style.display = 'none';
  if (camera) input.setAttribute('capture', 'environment');
  final selection = Completer<web.File?>();
  input.addEventListener(
    'change',
    (web.Event _) {
      if (!selection.isCompleted) selection.complete(input.files?.item(0));
    }.toJS,
  );
  input.addEventListener(
    'cancel',
    (web.Event _) {
      if (!selection.isCompleted) selection.complete(null);
    }.toJS,
  );
  web.document.body?.appendChild(input);
  final web.File? file;
  try {
    input.click();
    file = await selection.future;
  } finally {
    input.remove();
  }
  if (file == null) return null;
  return _imageData(file, maxDim: maxDim, quality: quality);
}

Future<String> _imageData(
  web.File file, {
  required double maxDim,
  required double quality,
}) async {
  final url = web.URL.createObjectURL(file);
  try {
    final image = web.HTMLImageElement()..src = url;
    await image.decode().toDart;
    final width = image.naturalWidth;
    final height = image.naturalHeight;
    final scale = min(1.0, maxDim / max(width, height));
    final scaledWidth = max(1, (width * scale).round());
    final scaledHeight = max(1, (height * scale).round());
    final canvas = web.HTMLCanvasElement()
      ..width = scaledWidth
      ..height = scaledHeight;
    final context = canvas.getContext('2d') as web.CanvasRenderingContext2D;
    context.drawImage(
      image,
      0,
      0,
      width,
      height,
      0,
      0,
      scaledWidth,
      scaledHeight,
    );
    return canvas.toDataURL('image/jpeg', quality.toJS);
  } finally {
    web.URL.revokeObjectURL(url);
  }
}
