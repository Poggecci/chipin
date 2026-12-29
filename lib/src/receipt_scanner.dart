import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'device_picker.dart';
import 'group_setup.dart' show parsePersonNames;
import 'ledger.dart';
import 'receipt_canvas.dart';
import 'receipt_highlight_editor.dart';
import 'receipt_model.dart';
import 'receipt_ocr.dart';
import 'receipt_sample.dart';
import 'receipt_summary_sheet.dart';

Future<ReceiptSplitResult?> openReceiptScanner(
  BuildContext context, {
  ExpenseGroup? group,
  String? currency,
  String? initialTitle,
  String? initialPaidById,
  ReceiptRecord? initialReceipt,
  String? initialImageDataUrl,
  bool readOnly = false,
  ReceiptOcrEngine ocr = const DefaultReceiptOcrEngine(),
}) => Navigator.of(context).push<ReceiptSplitResult>(
  MaterialPageRoute(
    builder: (context) => ReceiptScannerPage(
      group: group,
      currency: currency ?? group?.currency ?? 'USD',
      initialTitle: initialTitle,
      initialPaidById: initialPaidById,
      initialReceipt: initialReceipt,
      initialImageDataUrl: initialImageDataUrl,
      readOnly: readOnly,
      ocr: ocr,
    ),
  ),
);

enum _ScanStatus { idle, scanning, done }

class ReceiptScannerPage extends StatefulWidget {
  const ReceiptScannerPage({
    super.key,
    this.group,
    required this.currency,
    this.initialTitle,
    this.initialPaidById,
    this.initialReceipt,
    this.initialImageDataUrl,
    this.readOnly = false,
    this.ocr = const DefaultReceiptOcrEngine(),
  });

  final ExpenseGroup? group;
  final String currency;
  final String? initialTitle;
  final String? initialPaidById;
  final ReceiptRecord? initialReceipt;
  final String? initialImageDataUrl;
  final bool readOnly;
  final ReceiptOcrEngine ocr;

  @override
  State<ReceiptScannerPage> createState() => _ReceiptScannerPageState();
}

class _ReceiptScannerPageState extends State<ReceiptScannerPage> {
  late List<Member> _members;
  late final TextEditingController _titleController;
  late final TextEditingController _evenTotalController;
  late final TextEditingController _evenTipController;

  late String _paidByMemberId;
  late ReceiptSplitMode _splitMode;
  late Set<String> _evenMemberIds;
  late bool _readOnly;
  ReceiptTool _activeTool = const PanTool();

  String? _imageId;
  bool _imageDirty = false;
  Uint8List? _imageBytes;
  String? _imageDataUrl;
  Size? _imageSize;
  String? _loadError;

  List<DetectedPrice> _detectedPrices = const [];
  _ScanStatus _scanStatus = _ScanStatus.idle;
  Future<List<DetectedPrice>>? _scanFuture;
  int _imageGeneration = 0;

  late List<ReceiptHighlight> _highlights;
  String? _selectedHighlightId;
  double? _manualTotal;
  double? _manualTip;
  bool _summaryExpanded = false;
  int _highlightCounter = 0;

  @override
  void initState() {
    super.initState();
    _readOnly = widget.readOnly;
    final existing = widget.group?.members ?? const <Member>[];
    if (existing.isEmpty) {
      _members = [Member(newId(), 'You')];
    } else {
      _members = [...existing]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    _paidByMemberId =
        widget.initialPaidById ??
        (_members.isNotEmpty ? _members.first.id : '');

    final initial = widget.initialReceipt;
    _splitMode = initial?.splitMode ?? ReceiptSplitMode.itemized;
    _highlights = initial != null ? [...initial.highlights] : const [];
    _highlightCounter = _highlights.length;
    _manualTotal = initial?.manualTotal;
    _manualTip = initial?.manualTip;
    _imageId = initial?.imageId;
    _evenMemberIds =
        initial != null && initial.evenMemberIds.isNotEmpty
        ? {...initial.evenMemberIds}
        : _members.map((m) => m.id).toSet();

    _titleController = TextEditingController(
      text: widget.initialTitle?.trim().isNotEmpty == true
          ? widget.initialTitle!.trim()
          : '',
    );
    _evenTotalController = TextEditingController(
      text: _manualTotal?.toStringAsFixed(2) ?? '',
    );
    _evenTipController = TextEditingController(
      text: _manualTip?.toStringAsFixed(2) ?? '',
    );

    final initialImg = widget.initialImageDataUrl;
    if (initialImg != null && initialImg.isNotEmpty) {
      unawaited(
        _setImageDataUrl(
          initialImg,
          preserveHighlights: true,
          runOcr: !_readOnly,
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _evenTotalController.dispose();
    _evenTipController.dispose();
    super.dispose();
  }

  ReceiptSummary get _summary => computeReceiptSummary(
    highlights: _highlights,
    members: _members,
    manualBillTotal: _manualTotal,
    manualTip: _manualTip,
    splitMode: _splitMode,
    evenSplitMemberIds: _evenMemberIds,
  );

  String? get _payerName =>
      _members.where((m) => m.id == _paidByMemberId).firstOrNull?.name;

  Future<void> _setImageDataUrl(
    String dataUrl, {
    String? suggestedTitle,
    bool preserveHighlights = false,
    bool runOcr = true,
  }) async {
    setState(() => _loadError = null);
    try {
      final bytes = Uri.parse(dataUrl).data!.contentAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final size = Size(
        frame.image.width.toDouble(),
        frame.image.height.toDouble(),
      );
      frame.image.dispose();
      codec.dispose();

      if (!mounted) return;
      final gen = ++_imageGeneration;
      if (runOcr) widget.ocr.warmup();

      setState(() {
        _imageBytes = bytes;
        _imageDataUrl = dataUrl;
        _imageSize = size;
        if (!preserveHighlights) {
          _imageId = newId();
          _imageDirty = true;
          _highlights = const [];
          _manualTotal = null;
          _manualTip = null;
        }
        _detectedPrices = const [];
        _selectedHighlightId = null;
        _activeTool = const PanTool();
        _scanStatus = runOcr ? _ScanStatus.scanning : _ScanStatus.done;
        if (suggestedTitle != null && _titleController.text.trim().isEmpty) {
          _titleController.text = suggestedTitle;
        }
      });

      if (!runOcr) return;
      _startOcrScan(dataUrl, gen);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load that photo. Try uploading another image.';
      });
    }
  }

  void _startOcrScan(String dataUrl, int gen) {
    final future = widget.ocr.scanReceiptPrices(dataUrl);
    _scanFuture = future;
    future
        .then((prices) {
          if (!mounted || gen != _imageGeneration) return;
          setState(() {
            _detectedPrices = prices;
            _scanStatus = _ScanStatus.done;
          });
        })
        .catchError((_) {
          if (!mounted || gen != _imageGeneration) return;
          setState(() => _scanStatus = _ScanStatus.done);
        });
  }

  void _unlockEditing() {
    setState(() {
      _readOnly = false;
      if (_imageDataUrl != null && _detectedPrices.isEmpty) {
        _scanStatus = _ScanStatus.scanning;
      }
    });
    final dataUrl = _imageDataUrl;
    if (dataUrl != null && _detectedPrices.isEmpty) {
      widget.ocr.warmup();
      _startOcrScan(dataUrl, _imageGeneration);
    }
  }

  Future<void> _pickPhoto({required bool camera}) async {
    setState(() => _loadError = null);
    try {
      final dataUrl = await pickReceiptPhoto(camera: camera);
      if (dataUrl == null || !mounted) return;
      await _setImageDataUrl(dataUrl);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadError =
            'Could not open that photo. Try uploading from your gallery.';
      });
    }
  }

  Future<void> _loadSample() async {
    final sample = await generateSampleReceipt();
    if (!mounted) return;
    await _setImageDataUrl(sample.dataUrl, suggestedTitle: 'La Esquina Bistro');
  }

  void _setSplitMode(ReceiptSplitMode mode) {
    setState(() {
      _splitMode = mode;
      if (mode == ReceiptSplitMode.even && _evenMemberIds.isEmpty) {
        _evenMemberIds = _members.map((m) => m.id).toSet();
      }
      if (mode == ReceiptSplitMode.even && _activeTool is PersonTool) {
        _activeTool = const TotalTool();
      }
    });
  }

  void _toggleEvenMember(String memberId) {
    setState(() {
      if (_evenMemberIds.contains(memberId)) {
        if (_evenMemberIds.length <= 1) return;
        _evenMemberIds = {..._evenMemberIds}..remove(memberId);
      } else {
        _evenMemberIds = {..._evenMemberIds, memberId};
      }
    });
  }

  void _handleAddStroke(HighlightStroke stroke, NormalizedBox box) {
    final tool = _activeTool;
    if (tool is PanTool || tool is EraseTool) return;

    if (tool is PersonTool) {
      final strokeCenterY = box.centerY;
      final existingIndex = _highlights.indexWhere((h) {
        if (h.role != HighlightRole.item) return false;
        final maxVert = max(h.box.height, box.height) * 0.6;
        if ((strokeCenterY - h.box.centerY).abs() > maxVert) return false;
        return boxOverlapRatio(h.box, box) >= 0.45;
      });
      if (existingIndex != -1) {
        final overlapping = _highlights[existingIndex];
        final pid = tool.memberId;
        final alreadyAssigned = overlapping.assignees.contains(pid);
        final nextAssignees = alreadyAssigned
            ? overlapping.assignees
            : [...overlapping.assignees, pid];
        final nextShares = Map<String, double>.of(overlapping.shares);
        if (!alreadyAssigned && !nextShares.containsKey(pid)) {
          nextShares[pid] = overlapping.splitMode == ItemSplitMode.exact
              ? 0
              : 1;
        }
        final updated = overlapping.copyWith(
          strokes: [...overlapping.strokes, stroke],
          assignees: nextAssignees,
          shares: nextShares,
        );
        setState(() {
          _highlights = [
            for (var i = 0; i < _highlights.length; i++)
              i == existingIndex ? updated : _highlights[i],
          ];
        });
        return;
      }
    }

    final role = switch (tool) {
      TotalTool() => HighlightRole.total,
      TipTool() => HighlightRole.tip,
      SubtotalTool() => HighlightRole.subtotal,
      _ => HighlightRole.item,
    };

    final id = 'hl_${++_highlightCounter}';
    final newHighlight = ReceiptHighlight(
      id: id,
      role: role,
      strokes: [stroke],
      box: box,
      ocrStatus: HighlightOcrStatus.pending,
      assignees: tool is PersonTool ? [tool.memberId] : const [],
      shares: tool is PersonTool ? {tool.memberId: 1} : const {},
    );

    setState(() {
      final filtered =
          role == HighlightRole.total ||
              role == HighlightRole.tip ||
              role == HighlightRole.subtotal
          ? _highlights.where((h) => h.role != role).toList()
          : _highlights;
      _highlights = [...filtered, newHighlight];
      if (role == HighlightRole.total) _manualTotal = null;
      if (role == HighlightRole.tip) _manualTip = null;
    });

    unawaited(_resolveHighlightAmount(id, box, _imageGeneration));
  }

  Future<void> _resolveHighlightAmount(
    String id,
    NormalizedBox box,
    int gen,
  ) async {
    var prices = _detectedPrices;
    if (prices.isEmpty && _scanFuture != null) {
      try {
        prices = await _scanFuture!;
      } catch (_) {
        prices = const [];
      }
    }
    if (!mounted || gen != _imageGeneration) return;

    final matched = matchBoxToDetectedPrice(box, prices);
    if (matched != null) {
      _patchHighlight(
        id,
        (h) => h.copyWith(
          amount: matched.amount,
          ocrRawText: matched.rawText,
          label: matched.label,
          box: matched.box,
          ocrStatus: HighlightOcrStatus.done,
        ),
      );
      return;
    }

    final dataUrl = _imageDataUrl;
    if (dataUrl == null) {
      _patchHighlight(
        id,
        (h) => h.copyWith(ocrStatus: HighlightOcrStatus.failed),
      );
      return;
    }

    final dollarCount = prices
        .where((p) => RegExp(r'[\$Ss]').hasMatch(p.rawText))
        .length;
    final expectDollarPrefix =
        prices.length >= 2 && dollarCount / prices.length >= 0.4;

    try {
      final result = await widget.ocr.recognizeCrop(
        dataUrl,
        box,
        expectDollarPrefix: expectDollarPrefix,
      );
      if (!mounted || gen != _imageGeneration) return;
      _patchHighlight(
        id,
        (h) => h.copyWith(
          amount: result.amount,
          ocrRawText: result.rawText,
          ocrStatus: result.amount != null
              ? HighlightOcrStatus.done
              : HighlightOcrStatus.failed,
        ),
      );
    } catch (_) {
      if (!mounted || gen != _imageGeneration) return;
      _patchHighlight(
        id,
        (h) => h.copyWith(ocrStatus: HighlightOcrStatus.failed),
      );
    }
  }

  void _patchHighlight(
    String id,
    ReceiptHighlight Function(ReceiptHighlight) update,
  ) {
    setState(() {
      _highlights = [
        for (final h in _highlights) h.id == id ? update(h) : h,
      ];
    });
  }

  void _deleteHighlight(String id) {
    setState(() {
      _highlights = _highlights.where((h) => h.id != id).toList();
      if (_selectedHighlightId == id) _selectedHighlightId = null;
    });
  }

  void _undo() {
    if (_highlights.isEmpty) return;
    setState(() {
      _highlights = _highlights.sublist(0, _highlights.length - 1);
    });
  }

  Future<void> _openHighlightEditor(String id) async {
    final highlight = _highlights.where((h) => h.id == id).firstOrNull;
    if (highlight == null) return;
    setState(() => _selectedHighlightId = id);
    await showReceiptHighlightEditor(
      context,
      highlight: highlight,
      members: _members,
      currency: widget.currency,
      readOnly: _readOnly,
      onUpdate: (updated) => _patchHighlight(id, (_) => updated),
      onDelete: () => _deleteHighlight(id),
    );
    if (mounted) setState(() => _selectedHighlightId = null);
  }

  Future<void> _openPeopleSheet() async {
    final existingIds = {
      for (final m in widget.group?.members ?? const <Member>[]) m.id,
    };
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PeopleSheet(
        members: _members,
        canRemoveMember: (member) =>
            !existingIds.contains(member.id) &&
            _members.length > 1 &&
            !_highlights.any((h) => h.assignees.contains(member.id)),
        onAddNames: (names) {
          final addedMembers = [
            for (final name in names) Member(newId(), name),
          ];
          setState(() {
            _members = [..._members, ...addedMembers];
            _evenMemberIds = {
              ..._evenMemberIds,
              for (final m in addedMembers) m.id,
            };
            if (_splitMode == ReceiptSplitMode.itemized) {
              _activeTool = PersonTool(addedMembers.first.id);
            }
          });
          return _members;
        },
        onRemoveMember: (member) {
          if (_members.length <= 1) return _members;
          final isUsed = _highlights.any(
            (h) => h.assignees.contains(member.id),
          );
          if (isUsed) return _members;
          setState(() {
            _members = _members.where((m) => m.id != member.id).toList();
            _evenMemberIds = {..._evenMemberIds}..remove(member.id);
            if (_evenMemberIds.isEmpty) {
              _evenMemberIds = {_members.first.id};
            }
            if (_paidByMemberId == member.id) {
              _paidByMemberId = _members.first.id;
            }
            if (_activeTool == PersonTool(member.id)) {
              _activeTool = PersonTool(_members.first.id);
            }
          });
          return _members;
        },
      ),
    );
  }

  void _saveSplit() {
    final summary = _summary;
    final split = toLedgerSplit(summary, widget.currency);
    if (split.totalMinor <= 0) {
      _showSnack('Highlight items or enter a total amount first.');
      return;
    }
    if (split.beneficiaries.isEmpty) {
      _showSnack('Assign at least one person to split this receipt.');
      return;
    }
    if (_paidByMemberId.isEmpty) {
      _showSnack('Add at least one person to the group first.');
      return;
    }

    final title = _titleController.text.trim().isEmpty
        ? 'Receipt'
        : _titleController.text.trim();
    final note = formatShareSummaryText(
      summary,
      widget.currency,
      payerName: _payerName,
    );

    final imageId = _imageDataUrl != null ? (_imageId ?? newId()) : null;
    final receipt = ReceiptRecord(
      imageId: imageId,
      splitMode: _splitMode,
      highlights: _highlights,
      manualTotal: _manualTotal,
      manualTip: _manualTip,
      evenMemberIds: _splitMode == ReceiptSplitMode.even
          ? _evenMemberIds
          : const {},
    );

    Navigator.of(context).pop(
      ReceiptSplitResult(
        title: title,
        currency: widget.currency,
        amount: split.totalMinor,
        paidByMemberId: _paidByMemberId,
        beneficiaries: split.beneficiaries,
        members: List.unmodifiable(_members),
        note: note,
        receipt: receipt,
        imageDataUrl: _imageDirty ? _imageDataUrl : null,
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: const TextStyle(fontSize: 14)),
          behavior: SnackBarBehavior.fixed,
          backgroundColor: const Color(0xFF323232),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final summary = _summary;
    final split = toLedgerSplit(summary, widget.currency);
    final canSave = split.totalMinor > 0 && split.beneficiaries.isNotEmpty;
    final hasImage = _imageBytes != null && _imageSize != null;
    final isEvenMode = _splitMode == ReceiptSplitMode.even;

    return Scaffold(
      backgroundColor: chipBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(canSave: canSave, hasImage: hasImage),
            if (!_readOnly) _buildModeSwitcher(isEvenMode: isEvenMode),
            Expanded(
              child: !hasImage && isEvenMode
                  ? _buildEvenOnlyBody(summary)
                  : !hasImage
                  ? _buildEmptyReceiptState()
                  : _buildCanvasWorkspace(isEvenMode: isEvenMode),
            ),
            if (hasImage || isEvenMode)
              ReceiptSummarySheet(
                summary: summary,
                currency: widget.currency,
                payerName: _payerName,
                manualTotal: _manualTotal,
                manualTip: _manualTip,
                expanded: _summaryExpanded,
                readOnly: _readOnly,
                onToggleExpanded: () =>
                    setState(() => _summaryExpanded = !_summaryExpanded),
                onChangeManualTotal: (v) => setState(() => _manualTotal = v),
                onChangeManualTip: (v) => setState(() => _manualTip = v),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar({required bool canSave, required bool hasImage}) =>
      Material(
        color: chipAccent,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back',
                color: Colors.white,
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: _readOnly
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          _titleController.text.trim().isEmpty
                              ? 'Receipt'
                              : _titleController.text.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
                    : TextField(
                        key: const Key('receipt-title'),
                        controller: _titleController,
                        cursorColor: Colors.white,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Receipt title...',
                          hintStyle: TextStyle(color: chipTint, fontSize: 18),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                        ),
                      ),
              ),
              if (_members.isNotEmpty)
                Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: chipAccentSelected,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 14,
                        color: chipTint,
                      ),
                      const SizedBox(width: 4),
                      if (_readOnly)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 84),
                          child: Text(
                            _payerName ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _paidByMemberId,
                            dropdownColor: chipPaper,
                            iconSize: 16,
                            iconEnabledColor: Colors.white,
                            selectedItemBuilder: (context) => [
                              for (final m in _members)
                                Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 74,
                                    ),
                                    child: Text(
                                      m.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                            items: [
                              for (final m in _members)
                                DropdownMenuItem(
                                  value: m.id,
                                  child: Text(
                                    m.name,
                                    style: const TextStyle(
                                      color: chipInk,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _paidByMemberId = v);
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              if (hasImage && !_readOnly)
                IconButton(
                  tooltip: 'Replace receipt photo',
                  color: Colors.white,
                  icon: const Icon(Icons.camera_alt_outlined, size: 20),
                  onPressed: () => _pickPhoto(camera: false),
                ),
              if (_readOnly)
                ChipHeaderAction(
                  'EDIT',
                  _unlockEditing,
                  key: const Key('receipt-edit'),
                  color: Colors.white,
                )
              else
                ChipHeaderAction(
                  'SAVE',
                  _saveSplit,
                  key: const Key('receipt-save'),
                  color: canSave ? Colors.white : chipTint,
                ),
            ],
          ),
        ),
      );

  Widget _buildModeSwitcher({required bool isEvenMode}) => Material(
    color: chipAccent,
    child: SizedBox(
      height: 46,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ModeTab(
            icon: Icons.border_color_outlined,
            label: 'Itemized',
            selected: !isEvenMode,
            onTap: () => _setSplitMode(ReceiptSplitMode.itemized),
          ),
          const SizedBox(width: 6),
          _ModeTab(
            icon: Icons.percent,
            label: 'Split Total',
            selected: isEvenMode,
            onTap: () => _setSplitMode(ReceiptSplitMode.even),
          ),
        ],
      ),
    ),
  );

  Widget _buildEmptyReceiptState() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 34,
              backgroundColor: chipPaper,
              foregroundColor: chipAccent,
              child: ChipLineIcon(ChipLineGlyph.receipt, size: 30),
            ),
            const SizedBox(height: 20),
            const Text(
              'Snap, highlight, split.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: chipInk,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Highlight each person's items in their color, then highlight the final total. Receipt images stay offline on your device.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: chipMuted,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            if (_loadError != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFECDD3)),
                ),
                child: Text(
                  _loadError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFBE123C),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: chipAccent,
                  foregroundColor: Colors.white,
                  elevation: 1.6,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const StadiumBorder(),
                ),
                onPressed: () => _pickPhoto(camera: true),
                icon: const Icon(Icons.camera_alt_outlined, size: 20),
                label: const Text(
                  'Take Receipt Photo',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: chipPaper,
                  foregroundColor: chipAccent,
                  elevation: 1.2,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const StadiumBorder(),
                ),
                onPressed: () => _pickPhoto(camera: false),
                icon: const Icon(Icons.upload_outlined, size: 18),
                label: const Text(
                  'Upload Image',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: chipAccent,
                  side: const BorderSide(color: Color(0xFFD1C4E9)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: const StadiumBorder(),
                ),
                onPressed: _loadSample,
                icon: const Icon(Icons.receipt_long_outlined, size: 18),
                label: const Text(
                  'Try Sample Receipt',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildEvenOnlyBody(ReceiptSummary summary) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Total & Tip Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: chipPaper,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E0EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TOTAL AMOUNT',
                style: TextStyle(
                  color: chipMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: chipBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD8D0E4)),
                ),
                child: Row(
                  children: [
                    Text(
                      currencySymbol(widget.currency),
                      style: const TextStyle(
                        color: chipMuted,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _evenTotalController,
                        cursorColor: chipAccent,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(
                          color: chipInk,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: const InputDecoration(
                          hintText: '0.00',
                          hintStyle: TextStyle(color: Color(0xFF9E9E9E)),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                        onChanged: (v) {
                          final trimmed = v.trim().replaceAll(',', '.');
                          if (trimmed.isEmpty) {
                            setState(() => _manualTotal = null);
                          } else {
                            final n = double.tryParse(trimmed);
                            if (n != null && n >= 0) {
                              setState(() => _manualTotal = n);
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Tip:',
                        style: TextStyle(color: chipMuted, fontSize: 12),
                      ),
                      const SizedBox(width: 6),
                      for (final pct in const [15, 18, 20, 22])
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: GestureDetector(
                            onTap: () {
                              final base = _manualTotal ?? 0;
                              if (base <= 0) return;
                              final tip =
                                  ((base * (pct / 100)) * 100).round() / 100;
                              _evenTipController.text = tip.toStringAsFixed(2);
                              setState(() => _manualTip = tip);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: chipTint,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '$pct%',
                                style: const TextStyle(
                                  color: chipAccentDark,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(
                    width: 78,
                    child: TextField(
                      controller: _evenTipController,
                      cursorColor: chipAccent,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: chipAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: '0.00',
                        hintStyle: const TextStyle(color: Color(0xFF9E9E9E)),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        filled: true,
                        fillColor: chipBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFFD8D0E4),
                          ),
                        ),
                      ),
                      onChanged: (v) {
                        final trimmed = v.trim().replaceAll(',', '.');
                        if (trimmed.isEmpty) {
                          setState(() => _manualTip = null);
                        } else {
                          final n = double.tryParse(trimmed);
                          if (n != null && n >= 0) {
                            setState(() => _manualTip = n);
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Split Evenly Between Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: chipPaper,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E0EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SPLIT EVENLY BETWEEN (${_evenMemberIds.length})',
                    style: const TextStyle(
                      color: chipMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                  GestureDetector(
                    key: const Key('receipt-add-person'),
                    onTap: _openPeopleSheet,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 15, color: chipAccent),
                        SizedBox(width: 2),
                        Text(
                          'Add person',
                          style: TextStyle(
                            color: chipAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (summary.effectiveTotal > 0 && _evenMemberIds.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  '${formatReceiptCurrency(summary.effectiveTotal / _evenMemberIds.length, widget.currency)} each',
                  style: const TextStyle(
                    color: chipAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (index, member) in _members.indexed)
                    _EvenMemberPill(
                      name: member.name,
                      color: receiptMemberColor(index),
                      included: _evenMemberIds.contains(member.id),
                      onTap: () => _toggleEvenMember(member.id),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: chipAccent,
            backgroundColor: chipPaper,
            side: const BorderSide(color: Color(0xFFD1C4E9)),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: const StadiumBorder(),
          ),
          onPressed: () => _pickPhoto(camera: false),
          icon: const Icon(Icons.camera_alt_outlined, size: 18),
          label: const Text(
            'Attach Receipt Photo',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  Widget _buildCanvasWorkspace({required bool isEvenMode}) => Column(
    children: [
      Expanded(
        child: Stack(
          children: [
            ReceiptCanvas(
              imageBytes: _imageBytes!,
              imageSize: _imageSize!,
              highlights: _highlights,
              detectedPrices: _readOnly ? const [] : _detectedPrices,
              members: _members,
              activeTool: _readOnly ? const PanTool() : _activeTool,
              selectedHighlightId: _selectedHighlightId,
              currency: widget.currency,
              onAddStroke: _handleAddStroke,
              onSelectHighlight: _openHighlightEditor,
              onDeleteHighlight: _deleteHighlight,
            ),
            if (_scanStatus == _ScanStatus.scanning)
              Positioned(
                left: 12,
                top: 12,
                child: IgnorePointer(
                  child: _StatusBadge(
                    borderColor: chipAccent,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: chipAccent,
                          ),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Scanning receipt...',
                          style: TextStyle(
                            color: chipInk,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (_scanStatus == _ScanStatus.done &&
                _detectedPrices.isNotEmpty)
              Positioned(
                left: 12,
                top: 12,
                child: IgnorePointer(
                  child: _StatusBadge(
                    borderColor: const Color(0xFF10B981),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          size: 14,
                          color: Color(0xFF15803D),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${_detectedPrices.length} prices ready',
                          style: const TextStyle(
                            color: Color(0xFF15803D),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (_highlights.isEmpty &&
                _scanStatus == _ScanStatus.done &&
                !_readOnly)
              Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: IgnorePointer(
                  child: Center(
                    child: _StatusBadge(
                      borderColor: const Color(0xFFE5E0EB),
                      child: const Text(
                        'Pick a person below & highlight prices',
                        style: TextStyle(
                          color: chipInk,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),

      // Highlighter Palette Toolbar (or Read-Only Audit Bar)
      if (_readOnly)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: chipPaper,
            border: Border(top: BorderSide(color: Color(0xFFE5E0EB))),
          ),
          child: const Row(
            children: [
              Icon(Icons.lock_outline, size: 16, color: chipAccent),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Audit view · Tap any pill to inspect OCR & split, or EDIT to adjust',
                  style: TextStyle(color: chipMuted, fontSize: 12),
                ),
              ),
            ],
          ),
        )
      else
      Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: const BoxDecoration(
          color: chipPaper,
          border: Border(top: BorderSide(color: Color(0xFFE5E0EB))),
        ),
        child: Column(
          children: [
            // Row 1: People highlighters (Itemized) OR Split-Between toggles (Even)
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  if (isEvenMode) ...[
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          'SPLIT ÷${_evenMemberIds.length}:',
                          style: const TextStyle(
                            color: chipMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    for (final (index, member) in _members.indexed)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _EvenMemberPill(
                          name: member.name,
                          color: receiptMemberColor(index),
                          included: _evenMemberIds.contains(member.id),
                          onTap: () => _toggleEvenMember(member.id),
                        ),
                      ),
                  ] else
                    for (final (index, member) in _members.indexed)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _PersonHighlighterChip(
                          name: member.name,
                          color: receiptMemberColor(index),
                          active: _activeTool == PersonTool(member.id),
                          onTap: () => setState(
                            () => _activeTool = PersonTool(member.id),
                          ),
                        ),
                      ),
                  Tooltip(
                    message: 'Add person',
                    child: GestureDetector(
                      key: const Key('receipt-add-person-toolbar'),
                      onTap: _openPeopleSheet,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: chipBackground,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFD1C4E9)),
                        ),
                        child: const Icon(
                          Icons.add,
                          size: 18,
                          color: chipAccent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Row 2: Special highlighters + Pan, Erase, Undo
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Wrap(
                  spacing: 6,
                  children: [
                    _SpecialToolChip(
                      label: 'Total',
                      color: receiptTotalColor,
                      active: _activeTool is TotalTool,
                      onTap: () =>
                          setState(() => _activeTool = const TotalTool()),
                    ),
                    _SpecialToolChip(
                      label: 'Tip',
                      color: receiptTipColor,
                      active: _activeTool is TipTool,
                      onTap: () =>
                          setState(() => _activeTool = const TipTool()),
                    ),
                    _SpecialToolChip(
                      label: 'Sub',
                      color: receiptSubtotalColor,
                      active: _activeTool is SubtotalTool,
                      onTap: () =>
                          setState(() => _activeTool = const SubtotalTool()),
                    ),
                  ],
                ),
                Row(
                  children: [
                    _ToolIconButton(
                      icon: Icons.pan_tool_outlined,
                      tooltip: 'Pan / Move receipt',
                      active: _activeTool is PanTool,
                      activeColor: chipAccent,
                      onTap: () =>
                          setState(() => _activeTool = const PanTool()),
                    ),
                    const SizedBox(width: 6),
                    _ToolIconButton(
                      icon: Icons.auto_fix_off_outlined,
                      tooltip: 'Tap a highlight to erase',
                      active: _activeTool is EraseTool,
                      activeColor: receiptTotalColor,
                      onTap: () =>
                          setState(() => _activeTool = const EraseTool()),
                    ),
                    const SizedBox(width: 6),
                    _ToolIconButton(
                      icon: Icons.undo,
                      tooltip: 'Undo last highlight',
                      active: false,
                      activeColor: chipAccent,
                      enabled: _highlights.isNotEmpty,
                      onTap: _undo,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

class _PeopleSheet extends StatefulWidget {
  const _PeopleSheet({
    required this.members,
    required this.canRemoveMember,
    required this.onAddNames,
    required this.onRemoveMember,
  });

  final List<Member> members;
  final bool Function(Member) canRemoveMember;
  final List<Member> Function(List<String>) onAddNames;
  final List<Member> Function(Member) onRemoveMember;

  @override
  State<_PeopleSheet> createState() => _PeopleSheetState();
}

class _PeopleSheetState extends State<_PeopleSheet> {
  final _nameController = TextEditingController();
  final _nameFocus = FocusNode();
  late List<Member> _members;

  @override
  void initState() {
    super.initState();
    _members = widget.members;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _addPeople({bool keepFocus = true}) {
    final parsed = parsePersonNames(
      _nameController.text,
      _members.map((m) => m.name),
    );
    if (parsed.added.isEmpty) return;
    setState(() {
      _members = widget.onAddNames(parsed.added);
      _nameController.clear();
    });
    if (keepFocus) _nameFocus.requestFocus();
  }

  void _finish() {
    if (_nameController.text.trim().isNotEmpty) {
      _addPeople(keepFocus: false);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final parsedPreview = parsePersonNames(
      _nameController.text,
      _members.map((m) => m.name),
    ).added;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        decoration: const BoxDecoration(
          color: chipPaper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'People',
                    style: TextStyle(
                      color: chipInk,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: chipMuted),
                    onPressed: _finish,
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE5E0EB)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: chipBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD8D0E4)),
                      ),
                      child: TextField(
                        key: const Key('receipt-add-person-input'),
                        controller: _nameController,
                        focusNode: _nameFocus,
                        autofocus: true,
                        cursorColor: chipAccent,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        style: const TextStyle(color: chipInk, fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'Alice, Bob, Carol...',
                          hintStyle: TextStyle(color: Color(0xFF9E9E9E)),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 11),
                        ),
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _addPeople(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    key: const Key('receipt-add-person-submit'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: chipAccent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: parsedPreview.isEmpty ? null : _addPeople,
                    child: Text(
                      parsedPreview.length > 1
                          ? 'Add ${parsedPreview.length}'
                          : 'Add',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: parsedPreview.length > 1
                    ? Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final name in parsedPreview)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: chipTint,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '+ $name',
                                style: const TextStyle(
                                  color: chipAccentDark,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      )
                    : const Text(
                        'Separate multiple names with commas',
                        style: TextStyle(color: chipMuted, fontSize: 11),
                      ),
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                itemCount: _members.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final member = _members[index];
                  final canRemove = widget.canRemoveMember(member);
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: chipBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E0EB)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: receiptMemberColor(index),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            member.name,
                            style: const TextStyle(
                              color: chipInk,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (canRemove)
                          InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => setState(
                              () => _members = widget.onRemoveMember(member),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.close,
                                size: 16,
                                color: chipMuted,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE5E0EB)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: chipAccent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 11,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: _finish,
                  child: const Text(
                    'Done',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Material(
      color: selected ? chipAccentSelected : Colors.transparent,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 36,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.borderColor, required this.child});

  final Color borderColor;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: chipPaper,
    elevation: 2,
    shadowColor: const Color(0x33241E30),
    borderRadius: BorderRadius.circular(999),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: child,
    ),
  );
}

class _PersonHighlighterChip extends StatelessWidget {
  const _PersonHighlighterChip({
    required this.name,
    required this.color,
    required this.active,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: active ? chipTint : chipBackground,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: active ? chipAccent : const Color(0xFFE5E0EB),
          width: active ? 1.5 : 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x26000000), width: 0.5),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            name,
            style: TextStyle(
              color: active ? chipAccentDark : chipInk,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _EvenMemberPill extends StatelessWidget {
  const _EvenMemberPill({
    required this.name,
    required this.color,
    required this.included,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool included;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: included ? chipTint : chipBackground,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: included ? chipAccent : const Color(0xFFE5E0EB),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            name,
            style: TextStyle(
              color: included ? chipAccentDark : chipMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (included) ...[
            const SizedBox(width: 5),
            const Icon(Icons.check, size: 14, color: chipAccent),
          ],
        ],
      ),
    ),
  );
}

class _SpecialToolChip extends StatelessWidget {
  const _SpecialToolChip({
    required this.label,
    required this.color,
    required this.active,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.14) : chipBackground,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: active ? color : const Color(0xFFE5E0EB),
          width: active ? 1.5 : 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: active ? chipInk : chipMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ToolIconButton extends StatelessWidget {
  const _ToolIconButton({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.activeColor,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Opacity(
      opacity: enabled ? 1 : 0.35,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: active
                ? activeColor.withValues(alpha: 0.14)
                : chipBackground,
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? activeColor : const Color(0xFFE5E0EB),
              width: active ? 1.5 : 1,
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: active ? activeColor : chipMuted,
          ),
        ),
      ),
    ),
  );
}
