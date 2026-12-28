import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'receipt_model.dart';

extension type _ChipinReceiptOcr(JSObject _) implements JSObject {
  external void warmup();
  external JSPromise<JSString> scanReceiptPrices(JSString dataUrl);
  external JSPromise<JSString> recognizeCrop(
    JSString dataUrl,
    JSNumber x,
    JSNumber y,
    JSNumber width,
    JSNumber height,
    JSBoolean expectDollarPrefix,
  );
}

_ChipinReceiptOcr? _bridge() => web.window.getProperty<_ChipinReceiptOcr?>(
  'chipinReceiptOcr'.toJS,
);

void warmupReceiptOcr() {
  _bridge()?.warmup();
}

Future<List<DetectedPrice>> scanReceiptPrices(String dataUrl) async {
  final bridge = _bridge();
  if (bridge == null) return const [];
  final raw = (await bridge.scanReceiptPrices(dataUrl.toJS).toDart).toDart;
  final decoded = jsonDecode(raw) as List<dynamic>;
  return [
    for (final item in decoded)
      DetectedPrice.fromJson(item as Map<String, dynamic>),
  ];
}

Future<({double? amount, String rawText})> recognizeReceiptCrop(
  String dataUrl,
  NormalizedBox box, {
  bool expectDollarPrefix = false,
}) async {
  final bridge = _bridge();
  if (bridge == null) return (amount: null, rawText: '');
  final raw =
      (await bridge
              .recognizeCrop(
                dataUrl.toJS,
                box.x.toJS,
                box.y.toJS,
                box.width.toJS,
                box.height.toJS,
                expectDollarPrefix.toJS,
              )
              .toDart)
          .toDart;
  final decoded = jsonDecode(raw) as Map<String, dynamic>;
  return (
    amount: (decoded['amount'] as num?)?.toDouble(),
    rawText: decoded['rawText'] as String? ?? '',
  );
}
