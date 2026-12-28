import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Generates a realistic high-resolution sample receipt PNG in memory
/// so users can immediately try highlighting, custom splits, and on-device OCR.
Future<({Uint8List bytes, String dataUrl})> generateSampleReceipt() async {
  const width = 760.0;
  const height = 1140.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, width, height));

  // Paper background with subtle warm off-white tone
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, width, height),
    Paint()..color = const Color(0xFFF8F6F0),
  );

  // Subtle paper grain
  final grainPaint = Paint()..color = const Color(0x04000000);
  for (var i = 0; i < 600; i++) {
    final x = (i * 97) % width;
    final y = (i * 173) % height;
    canvas.drawRect(Rect.fromLTWH(x, y, 2, 2), grainPaint);
  }

  TextPainter makeText(
    String text, {
    double size = 26,
    FontWeight weight = FontWeight.w500,
    Color color = const Color(0xFF1A1A1A),
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: size,
          fontWeight: weight,
          color: color,
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    return painter;
  }

  void centerText(
    String text,
    double y, {
    double size = 22,
    FontWeight weight = FontWeight.w500,
  }) {
    final tp = makeText(text, size: size, weight: weight);
    tp.paint(canvas, Offset((width - tp.width) / 2, y));
  }

  void row(
    String left,
    String right,
    double y, {
    bool bold = false,
    double size = 27,
  }) {
    final weight = bold ? FontWeight.w700 : FontWeight.w500;
    final leftTp = makeText(left, size: size, weight: weight);
    final rightTp = makeText(right, size: size, weight: weight);
    leftTp.paint(canvas, Offset(56, y));
    rightTp.paint(canvas, Offset(width - 56 - rightTp.width, y));
  }

  void dashedLine(double y) {
    final tp = makeText(
      '-' * 52,
      size: 22,
      color: const Color(0xFF555555),
    );
    tp.paint(canvas, Offset(56, y));
  }

  // Header
  centerText('LA ESQUINA BISTRO', 52, size: 36, weight: FontWeight.w700);
  centerText('412 CALLE SOL, SAN JUAN PR', 102, size: 21);
  centerText('TEL: (787) 555-0194', 134, size: 21);

  dashedLine(178);
  row('TABLE 14   GUESTS: 3', '12/21/2026', 210, size: 22);
  row('SERVER: MARIA', '08:15 PM', 244, size: 22);
  dashedLine(280);

  // Items
  var y = 324.0;
  const items = [
    ('1  TRUFFLE FRIES (SHARED)', '11.50'),
    ('1  MOFONGO CAMARONES', '22.00'),
    ('1  MAHI MAHI TACOS', '18.50'),
    ('1  CHURRASCO BOWL', '24.00'),
    ('2  PASSIONFRUIT MOJITO', '24.00'),
    ('1  MEDALLA DRAFT', '5.50'),
    ('1  FLAN DE QUESO', '8.50'),
  ];

  for (final (name, price) in items) {
    row(name, price, y, size: 26);
    y += 58;
  }

  dashedLine(y + 10);
  y += 52;

  row('SUBTOTAL', '114.00', y, bold: true, size: 28);
  y += 54;
  row('IVU TAX (11.5%)', '13.11', y, size: 26);
  y += 50;
  row('SUGGESTED TIP (18%)', '20.52', y, size: 26);
  y += 50;

  dashedLine(y);
  y += 42;

  row('TOTAL', '147.63', y, bold: true, size: 35);
  y += 76;

  centerText('THANK YOU FOR DINING WITH US!', y, size: 21, weight: FontWeight.w600);
  centerText('GRACIAS POR SU VISITA', y + 34, size: 19);

  final picture = recorder.endRecording();
  final image = await picture.toImage(width.toInt(), height.toInt());
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  final bytes = byteData!.buffer.asUint8List();
  final dataUrl = 'data:image/png;base64,${base64Encode(bytes)}';
  return (bytes: bytes, dataUrl: dataUrl);
}
