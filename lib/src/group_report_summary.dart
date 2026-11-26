part of 'group_reports.dart';

enum _SummaryOption {
  suggested('Suggested payments'),
  rates('Currency rates'),
  dates('Dates'),
  categories('Categories'),
  personTotals('Expenditure per person'),
  categoryTotals('Expenditure by category');

  const _SummaryOption(this.label);

  final String label;
}

class _SummaryPage extends StatefulWidget {
  const _SummaryPage({required this.group});

  final ExpenseGroup group;

  @override
  State<_SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<_SummaryPage> {
  final _options = <_SummaryOption>{_SummaryOption.dates};
  final _menu = GlobalKey();
  final _reportDate = DateTime.now();
  bool _excel = false;
  bool _saving = false;

  void _showOptions() {
    final anchor = _menu.currentContext!.findRenderObject()! as RenderBox;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final point = anchor.localToGlobal(Offset.zero, ancestor: overlay);
    showMenu<void>(
      context: context,
      position: RelativeRect.fromSize(
        Rect.fromLTWH(point.dx, point.dy + 4, anchor.size.width - 4, 0),
        overlay.size,
      ),
      constraints: BoxConstraints.tightFor(
        width: math.min(267, overlay.size.width - 16),
      ),
      menuPadding: EdgeInsets.zero,
      color: chipPaper,
      items: [
        PopupMenuItem<void>(
          enabled: false,
          padding: EdgeInsets.zero,
          child: StatefulBuilder(
            builder: (menuContext, updateMenu) => Column(
              children: [
                for (final option in _SummaryOption.values)
                  SwitchListTile(
                    value: _options.contains(option),
                    activeThumbColor: chipAccent,
                    title: Text(
                      option.label,
                      style: const TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    dense: true,
                    onChanged: (selected) {
                      if (option == _SummaryOption.categoryTotals && selected) {
                        Navigator.of(menuContext).pop();
                        _reportUnavailable(context, option.label);
                        return;
                      }
                      setState(() {
                        if (selected) {
                          _options.add(option);
                        } else {
                          _options.remove(option);
                        }
                      });
                      updateMenu(() {});
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _share(_SummaryReport report) async {
    if (_excel) {
      await _reportUnavailable(context, 'Excel export');
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final bytes = await _createPdf(report);
      final filename = widget.group.name.replaceAll(
        RegExp(r'[<>:"/\\|?*\x00-\x1f]'),
        '_',
      );
      await saveFile(
        bytes,
        '$filename.pdf',
        mimeType: 'application/pdf',
        share: true,
      );
    } catch (_) {
      if (mounted) {
        await chipNotice(context, 'ChipIn could not export the PDF.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _SummaryReport(widget.group, _reportDate, _options);
    return Scaffold(
      appBar: _ReportHeader(
        labels: const ['PDF', 'Excel'],
        selected: _excel ? 1 : 0,
        onSelected: (index) => setState(() => _excel = index == 1),
        action: ChipHeaderIcon(
          key: _menu,
          icon: Icons.more_vert,
          label: 'Summary options',
          width: 48,
          onPressed: _showOptions,
        ),
      ),
      body: _excel
          ? _SpreadsheetPreview(report: report)
          : _PdfPreview(report: report),
      floatingActionButton: FloatingActionButton(
        tooltip: _excel ? 'Export Excel' : 'Share PDF',
        onPressed: _saving ? null : () => _share(report),
        backgroundColor: chipAccent,
        foregroundColor: Colors.white,
        elevation: 6,
        child: _saving
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.share),
      ),
    );
  }
}

class _ReportCell {
  const _ReportCell(this.text) : numbers = null;
  const _ReportCell.numbers(String paid, String owed)
    : text = '',
      numbers = (paid, owed);

  final String text;
  final (String, String)? numbers;
}

class _SummaryBlock {
  const _SummaryBlock({
    required this.headings,
    required this.widths,
    required this.rows,
    this.title,
    this.balances,
    this.highlightFrom,
  });

  final List<String> headings;
  final List<double> widths;
  final List<List<_ReportCell>> rows;
  final String? title;
  final List<_ReportCell>? balances;
  final int? highlightFrom;

  double get width => widths.fold(0, (total, width) => total + width);
  bool highlights(int index) =>
      highlightFrom != null && index >= highlightFrom!;
}

class _SummaryReport {
  _SummaryReport(this.group, DateTime date, Set<_SummaryOption> options)
    : title =
          '${group.name} — ${DateFormat('MMMM d, yyyy', 'en_US').format(date)}',
      dates = options.contains(_SummaryOption.dates),
      categories = options.contains(_SummaryOption.categories),
      showSuggested = options.contains(_SummaryOption.suggested),
      showRates = options.contains(_SummaryOption.rates),
      showPersonTotals = options.contains(_SummaryOption.personTotals),
      totals = GroupTotals(group),
      entries = _entriesInCreationOrder(group.entries);

  static List<LedgerEntry> _entriesInCreationOrder(List<LedgerEntry> entries) {
    final ordered = entries.indexed.toList()
      ..sort((a, b) {
        final time = (a.$2.createdAt ?? a.$2.date).compareTo(
          b.$2.createdAt ?? b.$2.date,
        );
        return time != 0 ? time : a.$1.compareTo(b.$1);
      });
    return ordered.map((entry) => entry.$2).toList();
  }

  static const credit = Color(0xFF628F18);
  static const debit = Color(0xFFC61B13);
  static const shade = Color(0xFFF2EBFA);
  static const rule = Color(0xFF7556B8);
  static const subtitle = 'Created with ChipIn';

  final ExpenseGroup group;
  final String title;
  final bool dates;
  final bool categories;
  final bool showSuggested;
  final bool showRates;
  final bool showPersonTotals;
  final GroupTotals totals;
  final List<LedgerEntry> entries;
  final _dateFormat = DateFormat('M/d/yy', 'en_US');

  String _by(LedgerEntry entry) =>
      entry.paidBy.keys.map(group.nameOf).join(', ');
  String _entryTitle(LedgerEntry entry) =>
      entry.kind == EntryKind.payment ? 'Payment' : entry.title;
  String _date(LedgerEntry entry) =>
      entry.kind == EntryKind.payment ? '–' : _dateFormat.format(entry.date);
  String _created(LedgerEntry entry) =>
      _dateFormat.format(entry.createdAt ?? entry.date);
  String _amount(int minor) => amountInput(minor, group.currency);

  _ReportCell _memberCell(LedgerEntry entry, Member member) {
    final paid = entry.paidInGroupCurrency[member.id] ?? 0;
    final owed = entry.owedInGroupCurrency[member.id] ?? 0;
    final isFractional = entry.splitMode == SplitMode.shares;
    final weight = entry.beneficiaries[member.id] ?? 0;
    final shares = entry.beneficiaries.values.fold(
      0,
      (sum, value) => sum + value,
    );
    final displayOwed = isFractional && shares > 0
        ? (entry.baseAmount * weight / shares).round()
        : owed;
    return _ReportCell.numbers(
      paid == 0 ? '' : _amount(paid),
      displayOwed == 0 ? '' : '-${_amount(displayOwed)}',
    );
  }

  _SummaryBlock get main {
    final fixed = [
      'Title',
      'Amount',
      'By',
      if (dates) ...['Date', 'Created on'],
      if (categories) 'Category',
    ];
    return _SummaryBlock(
      headings: [...fixed, ...group.members.map((member) => member.name)],
      widths: [
        32,
        31,
        25,
        if (dates) ...[28, 32],
        if (categories) 35,
        for (final _ in group.members) 41,
      ],
      highlightFrom: fixed.length,
      rows: [
        for (final entry in entries)
          [
            _ReportCell(_entryTitle(entry)),
            _ReportCell(formatMoney(entry.baseAmount, group.currency)),
            _ReportCell(_by(entry)),
            if (dates) ...[
              _ReportCell(_date(entry)),
              _ReportCell(_created(entry)),
            ],
            if (categories)
              _ReportCell(entry.category.isEmpty ? '–' : entry.category),
            for (final member in group.members) _memberCell(entry, member),
          ],
      ],
      balances: [
        for (final _ in fixed) const _ReportCell(''),
        for (final member in group.members)
          _ReportCell(formatMoney(totals.balances[member.id]!, group.currency)),
      ],
    );
  }

  List<_SummaryBlock> get extras {
    final rates = {
      for (final entry in entries)
        if (entry.currency != group.currency)
          (entry.currency, entry.exchangeRate),
    };
    final settlements = [...totals.settlements]
      ..sort((a, b) {
        final payer = group.nameOf(a.from).compareTo(group.nameOf(b.from));
        return payer != 0
            ? payer
            : group.nameOf(a.to).compareTo(group.nameOf(b.to));
      });
    return [
      if (showSuggested && settlements.isNotEmpty)
        _SummaryBlock(
          title: 'Suggested payments',
          headings: const [],
          widths: const [23, 22, 23, 20],
          rows: [
            for (final payment in settlements)
              [
                _ReportCell(group.nameOf(payment.from)),
                const _ReportCell('owes'),
                _ReportCell(group.nameOf(payment.to)),
                _ReportCell(formatMoney(payment.amount, group.currency)),
              ],
          ],
        ),
      if (showRates && rates.isNotEmpty)
        _SummaryBlock(
          title: 'Currency rates',
          headings: const ['Currency', 'Rate'],
          widths: const [33, 58],
          rows: [
            for (final (currency, rate) in rates)
              [_ReportCell(currency), _ReportCell('$rate ${group.currency}')],
          ],
        ),
      if (showPersonTotals)
        _SummaryBlock(
          title: 'Expenditure per person',
          headings: const ['Person', 'Amount'],
          widths: const [47, 47],
          rows: [
            for (final member in group.members)
              [
                _ReportCell(member.name),
                _ReportCell(
                  formatMoney(totals.spending[member.id]!, group.currency),
                ),
              ],
            [
              const _ReportCell('Total'),
              _ReportCell(formatMoney(totals.total, group.currency)),
            ],
          ],
        ),
    ];
  }

  List<String> get spreadsheetHeadings => [
    'Title',
    'Amount',
    'Currency',
    'By',
    if (dates) ...['Date', 'Created'],
    if (categories) 'Category',
    ...group.members.map((member) => member.name),
  ];

  List<List<String>> get spreadsheetRows => [
    for (final entry in entries)
      [
        _entryTitle(entry),
        amountInput(entry.amount, entry.currency),
        entry.currency,
        _by(entry),
        if (dates) ...[_date(entry), _created(entry)],
        if (categories) entry.category,
        for (final member in group.members)
          _amount(
            (entry.paidInGroupCurrency[member.id] ?? 0) -
                (entry.owedInGroupCurrency[member.id] ?? 0),
          ),
      ],
  ];
}

class _PdfPreview extends StatelessWidget {
  const _PdfPreview({required this.report});

  final _SummaryReport report;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final pageWidth = math.min(640.0, constraints.maxWidth);
      final sheetHeight = pageWidth * 4 / 3;
      final top = math.max(12.0, (constraints.maxHeight - sheetHeight) / 2);
      final scale = pageWidth / 393;
      return ListView(
        padding: EdgeInsets.only(top: top, bottom: top),
        children: [
          Center(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Container(
                width: pageWidth,
                constraints: BoxConstraints(minHeight: sheetHeight),
                color: chipPaper,
                padding: EdgeInsets.all(pageWidth * .10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.title,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11.5 * scale,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2 * scale),
                    Text(
                      _SummaryReport.subtitle,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 7.5 * scale,
                      ),
                    ),
                    SizedBox(height: 28 * scale),
                    _PreviewTable(block: report.main, scale: scale),
                    for (final block in report.extras) ...[
                      SizedBox(height: 32 * scale),
                      _PreviewTable(block: block, scale: scale),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _PreviewTable extends StatelessWidget {
  const _PreviewTable({required this.block, required this.scale});

  final _SummaryBlock block;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final body = [
      for (final row in block.rows) TableRow(children: _cells(row)),
    ];
    return FittedBox(
      alignment: Alignment.centerLeft,
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: block.width * scale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (block.title != null)
              Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 4 * scale),
                  child: Text(
                    block.title!,
                    style: TextStyle(
                      fontSize: 5.3 * scale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            Table(
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              columnWidths: {
                for (final (index, width) in block.widths.indexed)
                  index: FixedColumnWidth(width * scale),
              },
              border: TableBorder(
                horizontalInside: BorderSide(
                  color: Colors.black26,
                  width: .35 * scale,
                ),
              ),
              children: [
                if (block.headings.isNotEmpty)
                  TableRow(
                    children: _cells(
                      block.headings.map(_ReportCell.new).toList(),
                      bold: true,
                      accent: true,
                    ),
                  ),
                ...body,
                if (block.balances != null)
                  TableRow(
                    children: _cells(
                      block.balances!,
                      bold: true,
                      topRule: true,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _cells(
    List<_ReportCell> cells, {
    bool bold = false,
    bool accent = false,
    bool topRule = false,
  }) => [
    for (final (index, cell) in cells.indexed)
      Container(
        height: 14.8 * scale,
        padding: EdgeInsets.symmetric(horizontal: 3.5 * scale),
        decoration: BoxDecoration(
          color: block.highlights(index) ? _SummaryReport.shade : null,
          border: accent || topRule
              ? Border(
                  top: topRule
                      ? BorderSide(
                          color: _SummaryReport.rule,
                          width: .8 * scale,
                        )
                      : BorderSide.none,
                  bottom: accent
                      ? BorderSide(
                          color: _SummaryReport.rule,
                          width: .8 * scale,
                        )
                      : BorderSide.none,
                )
              : null,
        ),
        alignment: index == 0 && !block.highlights(index)
            ? Alignment.centerLeft
            : Alignment.center,
        child: DefaultTextStyle(
          style: TextStyle(
            color: Colors.black,
            fontSize: 4.8 * scale,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: switch (cell.numbers) {
            (final paid, final owed) => Row(
              children: [
                Expanded(
                  child: Text(
                    paid,
                    style: const TextStyle(color: _SummaryReport.credit),
                  ),
                ),
                Expanded(
                  child: Text(
                    owed,
                    textAlign: TextAlign.right,
                    style: const TextStyle(color: _SummaryReport.debit),
                  ),
                ),
              ],
            ),
            null => Text(cell.text),
          },
        ),
      ),
  ];
}

class _SpreadsheetPreview extends StatelessWidget {
  const _SpreadsheetPreview({required this.report});

  final _SummaryReport report;

  static const _cellWidth = 56.0;
  static const _rowWidth = 44.0;
  static const _gray = Color(0xFFF0F0F0);
  static const _line = Color(0xFFC8C8C8);

  String _column(int index) {
    var alphabet = '';
    for (var value = index + 1; value > 0; value = (value - 1) ~/ 26) {
      alphabet = String.fromCharCode(65 + (value - 1) % 26) + alphabet;
    }
    return alphabet;
  }

  @override
  Widget build(BuildContext context) {
    final headings = report.spreadsheetHeadings;
    final rows = report.spreadsheetRows;
    return ColoredBox(
      color: chipPaper,
      child: Column(
        children: [
          ColoredBox(
            color: chipAccent,
            child: SizedBox(
              height: 48,
              width: double.infinity,
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Container(
                  width: 85,
                  height: 48,
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.white, width: 4),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'Summary',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: _rowWidth + headings.length * _cellWidth,
                child: ListView(
                  children: [
                    Row(
                      children: [
                        _cell(
                          '',
                          width: _rowWidth,
                          background: _gray,
                          centered: true,
                          height: 24,
                        ),
                        for (var index = 0; index < headings.length; index++)
                          _cell(
                            _column(index),
                            background: _gray,
                            centered: true,
                            height: 24,
                          ),
                      ],
                    ),
                    _sheetRow(
                      1,
                      [report.title],
                      bold: true,
                      span: 4,
                      count: headings.length,
                    ),
                    _sheetRow(
                      2,
                      [_SummaryReport.subtitle],
                      span: 3,
                      count: headings.length,
                    ),
                    _sheetRow(3, const [], count: headings.length),
                    _sheetRow(
                      4,
                      headings,
                      bold: true,
                      thick: true,
                      count: headings.length,
                    ),
                    for (final (index, row) in rows.indexed)
                      _sheetRow(
                        index + 5,
                        row,
                        thick: index == rows.length - 1,
                        count: headings.length,
                      ),
                    _sheetRow(
                      rows.length + 5,
                      const [],
                      count: headings.length,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sheetRow(
    int number,
    List<String> values, {
    required int count,
    bool bold = false,
    bool thick = false,
    int span = 1,
  }) => Row(
    children: [
      _cell('$number', width: _rowWidth, centered: true, background: _gray),
      for (var index = 0; index < count - span + 1; index++)
        _cell(
          index < values.length ? values[index] : '',
          width: index == 0 ? _cellWidth * span : _cellWidth,
          bold: bold,
          thick: thick,
          rightAligned: !bold && number >= 5 && index == 1,
        ),
    ],
  );

  Widget _cell(
    String value, {
    double width = _cellWidth,
    double height = 17,
    Color background = chipPaper,
    bool bold = false,
    bool centered = false,
    bool rightAligned = false,
    bool thick = false,
  }) => Container(
    width: width,
    height: height,
    padding: const EdgeInsets.symmetric(horizontal: 2),
    alignment: centered
        ? Alignment.center
        : rightAligned
        ? Alignment.centerRight
        : Alignment.centerLeft,
    decoration: BoxDecoration(
      color: background,
      border: Border(
        top: const BorderSide(color: _line, width: .5),
        left: const BorderSide(color: _line, width: .5),
        right: const BorderSide(color: _line, width: .5),
        bottom: BorderSide(
          color: thick ? Colors.black : _line,
          width: thick ? 1.6 : .5,
        ),
      ),
    ),
    child: Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.clip,
      style: TextStyle(
        color: Colors.black,
        fontSize: 12,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      ),
    ),
  );
}

Future<Uint8List> _createPdf(_SummaryReport report) async {
  final regular = await rootBundle.load('assets/fonts/roboto-regular.ttf');
  final bold = await rootBundle.load('assets/fonts/roboto-bold.ttf');
  final document = pw.Document(
    title: report.title,
    creator: 'ChipIn',
    theme: pw.ThemeData.withFont(
      base: pw.Font.ttf(regular),
      bold: pw.Font.ttf(bold),
    ),
  );
  document.addPage(
    pw.MultiPage(
      pageFormat: pdf.PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(49),
      maxPages: 1000,
      build: (context) => [
        pw.Text(
          report.title,
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          _SummaryReport.subtitle,
          style: const pw.TextStyle(fontSize: 11),
        ),
        pw.SizedBox(height: 36),
        _pdfTable(report.main),
        for (final block in report.extras) ...[
          pw.SizedBox(height: 28),
          pw.Text(
            block.title!,
            style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          _pdfTable(block),
        ],
      ],
    ),
  );
  return document.save();
}

pw.Table _pdfTable(_SummaryBlock block) {
  const currencyCredit = pdf.PdfColor.fromInt(0xFF628F18);
  const currencyDebit = pdf.PdfColor.fromInt(0xFFC61B13);
  const memberShade = pdf.PdfColor.fromInt(0xFFF2EBFA);
  const accent = pdf.PdfColor.fromInt(0xFF7556B8);
  final widthScale = math.min(
    1.45,
    (pdf.PdfPageFormat.a4.width - 98) / block.width,
  );

  pw.TableRow row(
    List<_ReportCell> values, {
    bool bold = false,
    bool header = false,
    bool footer = false,
  }) => pw.TableRow(
    repeat: header,
    children: [
      for (final (index, value) in values.indexed)
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 5),
          decoration: pw.BoxDecoration(
            color: block.highlights(index) ? memberShade : null,
            border: pw.Border(
              top: footer
                  ? const pw.BorderSide(color: accent, width: 1)
                  : pw.BorderSide.none,
              bottom: header
                  ? const pw.BorderSide(color: accent, width: 1)
                  : const pw.BorderSide(
                      color: pdf.PdfColors.grey400,
                      width: .3,
                    ),
            ),
          ),
          alignment: index == 0 ? pw.Alignment.centerLeft : pw.Alignment.center,
          child: switch (value.numbers) {
            (final paid, final owed) => pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    paid,
                    style: const pw.TextStyle(
                      fontSize: 7.2,
                      color: currencyCredit,
                    ),
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(
                    owed,
                    textAlign: pw.TextAlign.right,
                    style: const pw.TextStyle(
                      fontSize: 7.2,
                      color: currencyDebit,
                    ),
                  ),
                ),
              ],
            ),
            null => pw.Text(
              value.text,
              style: pw.TextStyle(
                fontSize: 7.2,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          },
        ),
    ],
  );

  return pw.Table(
    tableWidth: pw.TableWidth.min,
    defaultVerticalAlignment: pw.TableCellVerticalAlignment.full,
    columnWidths: {
      for (final (index, width) in block.widths.indexed)
        index: pw.FixedColumnWidth(width * widthScale),
    },
    children: [
      if (block.headings.isNotEmpty)
        row(
          block.headings.map(_ReportCell.new).toList(),
          header: true,
          bold: true,
        ),
      for (final cells in block.rows) row(cells),
      if (block.balances != null)
        row(block.balances!, footer: true, bold: true),
    ],
  );
}
