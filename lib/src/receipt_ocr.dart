import 'receipt_model.dart';
import 'receipt_ocr_stub.dart'
    if (dart.library.js_interop) 'receipt_ocr_web.dart'
    as impl;

abstract interface class ReceiptOcrEngine {
  void warmup();
  Future<List<DetectedPrice>> scanReceiptPrices(String dataUrl);
  Future<({double? amount, String rawText})> recognizeCrop(
    String dataUrl,
    NormalizedBox box, {
    bool expectDollarPrefix = false,
  });
}

final class DefaultReceiptOcrEngine implements ReceiptOcrEngine {
  const DefaultReceiptOcrEngine();

  @override
  void warmup() => impl.warmupReceiptOcr();

  @override
  Future<List<DetectedPrice>> scanReceiptPrices(String dataUrl) =>
      impl.scanReceiptPrices(dataUrl);

  @override
  Future<({double? amount, String rawText})> recognizeCrop(
    String dataUrl,
    NormalizedBox box, {
    bool expectDollarPrefix = false,
  }) => impl.recognizeReceiptCrop(
    dataUrl,
    box,
    expectDollarPrefix: expectDollarPrefix,
  );
}
