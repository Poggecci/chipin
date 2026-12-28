import 'receipt_model.dart';

void warmupReceiptOcr() {}

Future<List<DetectedPrice>> scanReceiptPrices(String dataUrl) async => const [];

Future<({double? amount, String rawText})> recognizeReceiptCrop(
  String dataUrl,
  NormalizedBox box, {
  bool expectDollarPrefix = false,
}) async => (amount: null, rawText: '');
