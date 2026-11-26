import 'dart:typed_data';

Future<void> saveFile(
  Uint8List bytes,
  String filename, {
  required String mimeType,
  required bool share,
}) async {
  throw UnsupportedError('File export requires a web browser.');
}
