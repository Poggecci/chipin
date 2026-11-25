import 'dart:math';

import 'exchange_rate_snapshot.dart';
import 'ledger.dart';

String? defaultRate(String source, String target) {
  if (source == target) return '1';
  final from = usdPerCurrencyUnit[source];
  final to = usdPerCurrencyUnit[target];
  if (from == null || to == null || from <= 0 || to <= 0) return null;
  return (from / to)
      .toStringAsFixed(12)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}

String rateLabel(String source, String target) {
  final value = double.tryParse(defaultRate(source, target) ?? '');
  if (value == null || value <= 0) return '';
  final decimals = max(
    currencyDecimals(target),
    (1 - log(value) / ln10).ceil().clamp(0, 9),
  );
  return currencyFormat(target, decimalDigits: decimals).format(value);
}
