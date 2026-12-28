import 'package:material_ui/material_ui.dart';

import 'currency_names.dart';
import 'exchange_rates.dart';

const chipAccent = Color(0xFF6243A6);
const chipAccentDark = Color(0xFF4E3288);
const chipAccentSelected = Color(0xFF7556B8);
const chipTint = Color(0xFFE8DDFB);
const chipBackground = Color(0xFFF5F3F8);
const chipPaper = Colors.white;
const chipInk = Color(0xFF241E30);
const chipMuted = Color(0xFF6A6374);

enum ChipLineGlyph { basket, arrow, person, receipt }

class ChipLineIcon extends StatelessWidget {
  const ChipLineIcon(this.glyph, {super.key, this.size = 24});

  final ChipLineGlyph glyph;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _ChipLinePainter(glyph));
}

class _ChipLinePainter extends CustomPainter {
  const _ChipLinePainter(this.glyph);

  final ChipLineGlyph glyph;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final paint = Paint()
      ..color = chipAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeJoin = StrokeJoin.round;
    switch (glyph) {
      case ChipLineGlyph.basket:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(2, 6, 22, 9),
            const Radius.circular(1.2),
          ),
          paint,
        );
        canvas.drawPath(
          Path()
            ..moveTo(4, 9)
            ..lineTo(5.4, 16.7)
            ..quadraticBezierTo(5.7, 18.5, 7.4, 18.5)
            ..lineTo(16.6, 18.5)
            ..quadraticBezierTo(18.3, 18.5, 18.6, 16.7)
            ..lineTo(20, 9),
          paint,
        );
        for (final x in [7.6, 10.55, 13.45, 16.4]) {
          canvas.drawLine(Offset(x, 10.8), Offset(x, 16.2), paint);
        }
      case ChipLineGlyph.arrow:
        canvas.drawLine(const Offset(5.5, 12), const Offset(18, 12), paint);
        canvas.drawPath(
          Path()
            ..moveTo(12.8, 5.7)
            ..lineTo(18.9, 12)
            ..lineTo(12.8, 18.3),
          paint,
        );
      case ChipLineGlyph.person:
        canvas.drawPath(
          Path()
            ..moveTo(4, 20)
            ..lineTo(4, 18.2)
            ..cubicTo(4, 16.5, 6.2, 15.8, 8.5, 15.1)
            ..cubicTo(10.3, 14.5, 10.6, 12.8, 9.2, 11.5)
            ..lineTo(9.2, 7.2)
            ..cubicTo(9.2, 4.8, 14.8, 4.8, 14.8, 7.2)
            ..lineTo(14.8, 11.5)
            ..cubicTo(13.4, 12.8, 13.7, 14.5, 15.5, 15.1)
            ..cubicTo(17.8, 15.8, 20, 16.5, 20, 18.2)
            ..lineTo(20, 20),
          paint,
        );
      case ChipLineGlyph.receipt:
        canvas.drawPath(
          Path()
            ..moveTo(5.5, 4)
            ..lineTo(18.5, 4)
            ..lineTo(18.5, 20)
            ..lineTo(16.2, 18.4)
            ..lineTo(14.0, 20)
            ..lineTo(12.0, 18.4)
            ..lineTo(10.0, 20)
            ..lineTo(7.8, 18.4)
            ..lineTo(5.5, 20)
            ..close(),
          paint,
        );
        canvas.drawLine(const Offset(8.5, 8.5), const Offset(15.5, 8.5), paint);
        canvas.drawLine(const Offset(8.5, 11.8), const Offset(15.5, 11.8), paint);
        canvas.drawLine(const Offset(8.5, 15.1), const Offset(13.0, 15.1), paint);
    }
  }

  @override
  bool shouldRepaint(_ChipLinePainter oldDelegate) =>
      glyph != oldDelegate.glyph;
}

ThemeData chipTheme() {
  final theme = ThemeData(
    useMaterial3: false,
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: chipBackground,
    canvasColor: chipPaper,
    colorScheme: const ColorScheme.light(
      primary: chipAccent,
      secondary: chipAccent,
      surface: chipPaper,
      onPrimary: Colors.white,
      onSurface: chipInk,
    ),
    dividerColor: const Color(0xFFE5E0EB),
    splashFactory: InkRipple.splashFactory,
  );
  return theme.copyWith(
    textTheme: theme.textTheme.apply(bodyColor: chipInk, displayColor: chipInk),
    appBarTheme: const AppBarTheme(
      backgroundColor: chipAccent,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
      backgroundColor: chipPaper,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: InputBorder.none,
      isDense: true,
      hintStyle: TextStyle(color: Color(0xFF9E9E9E)),
    ),
  );
}

class ChipHeader extends StatelessWidget implements PreferredSizeWidget {
  const ChipHeader({
    super.key,
    this.title,
    this.leading,
    this.trailing,
    this.back = false,
    this.color = chipAccent,
    this.foreground = Colors.white,
  });

  final String? title;
  final Widget? leading;
  final Widget? trailing;
  final bool back;
  final Color color;
  final Color foreground;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      child: IconTheme(
        data: IconThemeData(color: foreground, size: 22),
        child: SizedBox(
          height: 56,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 72),
                  child: Center(
                    child: Text(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              if (leading != null || back)
                Align(
                  alignment: Alignment.centerLeft,
                  child:
                      leading ??
                      ChipHeaderIcon(
                        icon: Icons.arrow_back,
                        label: 'Back',
                        onPressed: () => Navigator.maybePop(context),
                      ),
                ),
              if (trailing != null)
                Align(alignment: Alignment.centerRight, child: trailing),
            ],
          ),
        ),
      ),
    );
  }
}

class ChipHeaderIcon extends StatelessWidget {
  const ChipHeaderIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.width = 56,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: 56,
    child: IconButton(tooltip: label, icon: Icon(icon), onPressed: onPressed),
  );
}

class ChipHeaderAction extends StatelessWidget {
  const ChipHeaderAction(
    this.label,
    this.onPressed, {
    super.key,
    this.color = Colors.white,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      foregroundColor: color,
      disabledForegroundColor: color.withValues(alpha: .55),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      minimumSize: const Size(56, 56),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      shape: const RoundedRectangleBorder(),
    ),
    onPressed: onPressed,
    child: Text(label),
  );
}

class ChipPill extends StatelessWidget {
  const ChipPill(
    this.label,
    this.onPressed, {
    super.key,
    this.width,
    this.height = 42,
    this.fontSize = 14,
    this.elevation = 1.6,
  });

  final String label;
  final VoidCallback onPressed;
  final double? width;
  final double height;
  final double fontSize;
  final double elevation;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: chipPaper,
        foregroundColor: chipAccent,
        elevation: elevation,
        minimumSize: const Size(88, 0),
        padding: EdgeInsets.symmetric(horizontal: width == null ? 20 : 12),
        textStyle: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500),
        shape: const StadiumBorder(),
      ),
      onPressed: onPressed,
      child: Text(label),
    ),
  );
}

Future<T?> chipPush<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

Future<void> chipNotice(
  BuildContext context,
  String message, {
  String? title,
}) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: title == null ? null : Text(title),
    content: message.isEmpty ? null : Text(message),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('OK'),
      ),
    ],
  ),
);

Future<bool> chipConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: message.isEmpty ? null : Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

Future<String?> pickCurrency(
  BuildContext context,
  String selected, {
  String? baseCurrency,
  Iterable<String> recent = const [],
}) => chipPush<String>(
  context,
  _CurrencyPage(
    selected: selected,
    baseCurrency: baseCurrency ?? selected,
    recent: recent,
  ),
);

class _CurrencyPage extends StatefulWidget {
  const _CurrencyPage({
    required this.selected,
    required this.baseCurrency,
    required this.recent,
  });
  final String selected;
  final String baseCurrency;
  final Iterable<String> recent;

  @override
  State<_CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<_CurrencyPage> {
  static final _codes = currencyNames.keys.toList()..sort();
  bool _showRates = false;

  @override
  Widget build(BuildContext context) {
    final recent = {widget.baseCurrency, widget.selected, ...widget.recent};
    final currencies = [
      null,
      ...recent,
      null,
      ..._codes.where((code) => !recent.contains(code)),
    ];
    return Scaffold(
      appBar: ChipHeader(
        back: true,
        trailing: PopupMenuButton<String>(
          tooltip: 'More options',
          icon: const Icon(Icons.more_vert, color: Colors.white, size: 22),
          onSelected: (action) {
            if (action == 'toggle') {
              setState(() => _showRates = !_showRates);
            } else {
              chipNotice(
                context,
                'ChipIn is using its bundled exchange rates.',
              );
            }
          },
          offset: const Offset(-4, 8),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'toggle',
              child: Text(_showRates ? 'Hide rates' : 'Show rates'),
            ),
            const PopupMenuItem(value: 'update', child: Text('Update rates')),
          ],
        ),
      ),
      body: Material(
        color: chipPaper,
        child: ListView.builder(
          itemCount: currencies.length,
          itemBuilder: (context, index) {
            final code = currencies[index];
            if (code == null) {
              return SizedBox(
                height: index == 0 ? 28 : 22,
                child: const ColoredBox(color: chipBackground),
              );
            }
            return InkWell(
              onTap: () => Navigator.pop(context, code),
              child: Container(
                height: 54,
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFF7F7F7))),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    SizedBox(
                      width: 48,
                      child: Text(
                        code,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        currencyNames[code] ?? code,
                        style: const TextStyle(fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_showRates)
                      Text(
                        rateLabel(code, widget.baseCurrency),
                        style: const TextStyle(color: chipMuted, fontSize: 14),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
