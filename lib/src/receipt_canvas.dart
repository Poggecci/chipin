import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'ledger.dart';
import 'receipt_model.dart';

class ReceiptCanvas extends StatefulWidget {
  const ReceiptCanvas({
    super.key,
    required this.imageBytes,
    required this.imageSize,
    required this.highlights,
    required this.detectedPrices,
    required this.members,
    required this.activeTool,
    required this.selectedHighlightId,
    required this.currency,
    required this.onAddStroke,
    required this.onSelectHighlight,
    required this.onDeleteHighlight,
  });

  final Uint8List imageBytes;
  final Size imageSize;
  final List<ReceiptHighlight> highlights;
  final List<DetectedPrice> detectedPrices;
  final List<Member> members;
  final ReceiptTool activeTool;
  final String? selectedHighlightId;
  final String currency;
  final void Function(HighlightStroke stroke, NormalizedBox box) onAddStroke;
  final ValueChanged<String> onSelectHighlight;
  final ValueChanged<String> onDeleteHighlight;

  @override
  State<ReceiptCanvas> createState() => _ReceiptCanvasState();
}

final class _PillLayout {
  const _PillLayout({
    required this.highlight,
    required this.anchor,
    required this.left,
    required this.top,
    required this.borderColor,
  });

  final ReceiptHighlight highlight;
  final Offset anchor;
  final double left;
  final double top;
  final Color borderColor;
}

class _ReceiptCanvasState extends State<ReceiptCanvas> {
  double _tx = 0;
  double _ty = 0;
  double _scale = 1;
  Size _containerSize = Size.zero;

  List<NormalizedPoint>? _draftPoints;
  final Map<int, Offset> _pointers = {};
  bool _isDrawing = false;
  bool _isPanning = false;
  Offset? _lastPan;
  ({
    double distance,
    Offset mid,
    double startTx,
    double startTy,
    double startScale,
  })?
  _pinch;

  @override
  void didUpdateWidget(ReceiptCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.imageBytes, widget.imageBytes)) {
      _tx = 0;
      _ty = 0;
      _scale = 1;
      _draftPoints = null;
    }
  }

  Rect _baseRect(Size container) {
    if (container.width <= 0 ||
        container.height <= 0 ||
        widget.imageSize.width <= 0 ||
        widget.imageSize.height <= 0) {
      return Rect.zero;
    }
    const pad = 16.0;
    final availW = max(100.0, container.width - pad * 2);
    final availH = max(100.0, container.height - pad * 2);
    final imgRatio = widget.imageSize.width / widget.imageSize.height;
    final boxRatio = availW / availH;

    final double width;
    final double height;
    if (imgRatio > boxRatio) {
      width = availW;
      height = availW / imgRatio;
    } else {
      height = availH;
      width = availH * imgRatio;
    }
    return Rect.fromLTWH(
      (container.width - width) / 2,
      (container.height - height) / 2,
      width,
      height,
    );
  }

  Color _activeColor() => switch (widget.activeTool) {
    PersonTool(:final memberId) => _memberColor(memberId),
    TotalTool() => receiptTotalColor,
    TipTool() => receiptTipColor,
    SubtotalTool() => receiptSubtotalColor,
    PanTool() || EraseTool() => receiptPersonPalette.first,
  };

  Color _memberColor(String memberId) {
    final idx = widget.members.indexWhere((m) => m.id == memberId);
    return receiptMemberColor(idx < 0 ? 0 : idx);
  }

  Color _pillBorderColor(ReceiptHighlight h) => switch (h.role) {
    HighlightRole.total => receiptTotalColor,
    HighlightRole.tip => receiptTipColor,
    HighlightRole.subtotal => receiptSubtotalColor,
    HighlightRole.item =>
      h.assignees.isNotEmpty
          ? _memberColor(h.assignees.first)
          : receiptPersonPalette.first,
  };

  double _currentStrokeWidthRatio() => (0.022 / _scale).clamp(0.008, 0.028);

  NormalizedPoint? _localToNormalized(Offset local) {
    final base = _baseRect(_containerSize);
    if (base.width <= 0 || base.height <= 0) return null;
    final imgX = (local.dx - _tx) / _scale - base.left;
    final imgY = (local.dy - _ty) / _scale - base.top;
    return NormalizedPoint(
      (imgX / base.width).clamp(0.0, 1.0),
      (imgY / base.height).clamp(0.0, 1.0),
    );
  }

  Offset _normalizedToContainer(double nx, double ny, Rect base) => Offset(
    (base.left + nx * base.width) * _scale + _tx,
    (base.top + ny * base.height) * _scale + _ty,
  );

  NormalizedBox _computeStrokeBox(
    List<NormalizedPoint> points,
    double widthRatio,
  ) {
    final base = _baseRect(_containerSize);
    final aspect = base.width > 0 && base.height > 0
        ? base.width / base.height
        : 0.65;
    final halfX = widthRatio * 0.5;
    final halfY = widthRatio * aspect * 0.45;

    var minX = 1.0;
    var minY = 1.0;
    var maxX = 0.0;
    var maxY = 0.0;
    for (final p in points) {
      if (p.x < minX) minX = p.x;
      if (p.y < minY) minY = p.y;
      if (p.x > maxX) maxX = p.x;
      if (p.y > maxY) maxY = p.y;
    }

    final x = max(0.0, minX - halfX);
    final y = max(0.0, minY - halfY);
    final x2 = min(1.0, maxX + halfX);
    final y2 = min(1.0, maxY + halfY);
    return NormalizedBox(
      x: x,
      y: y,
      width: max(0.02, x2 - x),
      height: max(0.015, y2 - y),
    );
  }

  /// Computes non-overlapping screen positions for all floating highlight pills.
  /// Pills whose horizontal footprints overlap are vertically separated by at least
  /// [minSpacing] px, then shifted back into bounds if pushed past the bottom edge.
  List<_PillLayout> _computePillLayouts(Rect base) {
    if (base.width <= 0 || widget.highlights.isEmpty) return const [];

    const pillHeight = 26.0;
    const minSpacing = 30.0;
    const estWidth = 104.0;
    const topPad = 8.0;
    final maxLeft = max(8.0, _containerSize.width - estWidth - 8.0);
    final maxTop = max(topPad, _containerSize.height - pillHeight - 8.0);

    final items = [
      for (final h in widget.highlights)
        () {
          final anchor = _normalizedToContainer(h.box.right, h.box.centerY, base);
          final left = (anchor.dx + 6).clamp(8.0, maxLeft).toDouble();
          final desiredTop = (anchor.dy - pillHeight / 2)
              .clamp(topPad, maxTop)
              .toDouble();
          return (
            highlight: h,
            anchor: anchor,
            left: left,
            top: desiredTop,
            borderColor: _pillBorderColor(h),
          );
        }(),
    ]..sort((a, b) => a.top.compareTo(b.top));

    final tops = [for (final item in items) item.top];

    // Forward pass: push overlapping pills downward.
    for (var i = 1; i < items.length; i++) {
      for (var j = i - 1; j >= 0; j--) {
        if ((items[i].left - items[j].left).abs() < estWidth) {
          final minTop = tops[j] + minSpacing;
          if (tops[i] < minTop) tops[i] = minTop;
          break;
        }
      }
    }

    // Backward pass: if pushed past bottom bound, clamp and pull preceding pills up.
    for (var i = items.length - 1; i >= 0; i--) {
      if (tops[i] > maxTop) tops[i] = maxTop;
      for (var j = i - 1; j >= 0; j--) {
        if ((items[i].left - items[j].left).abs() < estWidth) {
          final maxPrevTop = tops[i] - minSpacing;
          if (tops[j] > maxPrevTop) tops[j] = max(topPad, maxPrevTop);
          break;
        }
      }
    }

    return [
      for (var i = 0; i < items.length; i++)
        _PillLayout(
          highlight: items[i].highlight,
          anchor: items[i].anchor,
          left: items[i].left,
          top: tops[i],
          borderColor: items[i].borderColor,
        ),
    ];
  }

  void _onPointerDown(PointerDownEvent event) {
    _pointers[event.pointer] = event.localPosition;

    if (_pointers.length == 2) {
      _isDrawing = false;
      _isPanning = false;
      setState(() => _draftPoints = null);
      final pts = _pointers.values.toList();
      _pinch = (
        distance: (pts[1] - pts[0]).distance,
        mid: (pts[0] + pts[1]) / 2,
        startTx: _tx,
        startTy: _ty,
        startScale: _scale,
      );
      return;
    }

    if (event.buttons == kMiddleMouseButton || widget.activeTool is PanTool) {
      _isPanning = true;
      _lastPan = event.localPosition;
      return;
    }

    if (widget.activeTool is EraseTool) {
      final pt = _localToNormalized(event.localPosition);
      if (pt == null) return;
      for (var i = widget.highlights.length - 1; i >= 0; i--) {
        if (widget.highlights[i].box.contains(pt)) {
          widget.onDeleteHighlight(widget.highlights[i].id);
          return;
        }
      }
      return;
    }

    final pt = _localToNormalized(event.localPosition);
    if (pt == null) return;
    _isDrawing = true;
    setState(() => _draftPoints = [pt]);
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (!_pointers.containsKey(event.pointer)) return;
    _pointers[event.pointer] = event.localPosition;

    if (_pointers.length == 2 && _pinch != null) {
      final pts = _pointers.values.toList();
      final dist = (pts[1] - pts[0]).distance;
      final mid = (pts[0] + pts[1]) / 2;
      final p = _pinch!;
      final factor = p.distance > 0 ? dist / p.distance : 1.0;
      final nextScale = (p.startScale * factor).clamp(0.8, 5.0);
      final ratio = nextScale / p.startScale;
      setState(() {
        _scale = nextScale;
        _tx = mid.dx - (p.mid.dx - p.startTx) * ratio;
        _ty = mid.dy - (p.mid.dy - p.startTy) * ratio;
      });
      return;
    }

    if (_isPanning && _lastPan != null) {
      final delta = event.localPosition - _lastPan!;
      _lastPan = event.localPosition;
      setState(() {
        _tx += delta.dx;
        _ty += delta.dy;
      });
      return;
    }

    if (_isDrawing) {
      final pt = _localToNormalized(event.localPosition);
      if (pt == null) return;
      final prev = _draftPoints;
      if (prev != null && prev.isNotEmpty) {
        final last = prev.last;
        final d = sqrt(pow(pt.x - last.x, 2) + pow(pt.y - last.y, 2));
        if (d < 0.004) return;
        setState(() => _draftPoints = [...prev, pt]);
      } else {
        setState(() => _draftPoints = [pt]);
      }
    }
  }

  void _onPointerUpOrCancel(int pointer) {
    _pointers.remove(pointer);
    if (_pointers.length < 2) _pinch = null;
    if (_isPanning) {
      _isPanning = false;
      _lastPan = null;
    }

    if (_isDrawing && _draftPoints != null && _draftPoints!.isNotEmpty) {
      _isDrawing = false;
      final points = _draftPoints!;
      final widthRatio = _currentStrokeWidthRatio();
      final stroke = HighlightStroke(
        color: _activeColor(),
        points: points,
        widthRatio: widthRatio,
      );
      final box = _computeStrokeBox(points, widthRatio);
      setState(() => _draftPoints = null);
      widget.onAddStroke(stroke, box);
    } else {
      _isDrawing = false;
      if (_draftPoints != null) setState(() => _draftPoints = null);
    }
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final cursor = event.localPosition;
    final factor = event.scrollDelta.dy < 0 ? 1.15 : 0.87;
    _zoomAround(cursor, factor);
  }

  void _zoomAround(Offset focal, double factor) {
    final nextScale = (_scale * factor).clamp(0.8, 5.0);
    final ratio = nextScale / _scale;
    setState(() {
      _scale = nextScale;
      _tx = focal.dx - (focal.dx - _tx) * ratio;
      _ty = focal.dy - (focal.dy - _ty) * ratio;
    });
  }

  void _zoomCenter(double factor) {
    _zoomAround(
      Offset(_containerSize.width / 2, _containerSize.height / 2),
      factor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cursor = switch (widget.activeTool) {
      PanTool() => SystemMouseCursors.grab,
      EraseTool() => SystemMouseCursors.forbidden,
      _ => SystemMouseCursors.precise,
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        _containerSize = Size(constraints.maxWidth, constraints.maxHeight);
        final base = _baseRect(_containerSize);
        final pillLayouts = _computePillLayouts(base);

        return MouseRegion(
          cursor: cursor,
          child: ClipRect(
            child: ColoredBox(
              color: const Color(0xFFEAE5F3),
              child: Stack(
                children: [
                  // Subtle dot grid background
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _DotGridPainter()),
                    ),
                  ),

                  // Interactive pointer layer for drawing, panning, zooming
                  Positioned.fill(
                    child: Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: _onPointerDown,
                      onPointerMove: _onPointerMove,
                      onPointerUp: (e) => _onPointerUpOrCancel(e.pointer),
                      onPointerCancel: (e) => _onPointerUpOrCancel(e.pointer),
                      onPointerSignal: _onPointerSignal,
                      child: base.width > 0
                          ? Stack(
                              children: [
                                Transform(
                                  transform: Matrix4.identity()
                                    ..translateByDouble(_tx, _ty, 0, 1)
                                    ..scaleByDouble(_scale, _scale, 1, 1),
                                  child: Stack(
                                    children: [
                                      Positioned(
                                        left: base.left,
                                        top: base.top,
                                        width: base.width,
                                        height: base.height,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Color(0x2B241E30),
                                                blurRadius: 18,
                                                offset: Offset(0, 6),
                                              ),
                                            ],
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            child: Stack(
                                              fit: StackFit.expand,
                                              children: [
                                                Image.memory(
                                                  widget.imageBytes,
                                                  fit: BoxFit.contain,
                                                  gaplessPlayback: true,
                                                ),
                                                CustomPaint(
                                                  painter: _HighlightPainter(
                                                    highlights:
                                                        widget.highlights,
                                                    detectedPrices:
                                                        widget.detectedPrices,
                                                    selectedId: widget
                                                        .selectedHighlightId,
                                                    draftStroke:
                                                        _draftPoints == null ||
                                                            _draftPoints!
                                                                .isEmpty
                                                        ? null
                                                        : HighlightStroke(
                                                            color:
                                                                _activeColor(),
                                                            points:
                                                                _draftPoints!,
                                                            widthRatio:
                                                                _currentStrokeWidthRatio(),
                                                          ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  // Leader lines for pills nudged vertically by de-overlapping
                  if (pillLayouts.isNotEmpty)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _PillLeaderPainter(layouts: pillLayouts),
                        ),
                      ),
                    ),

                  // Floating tap-to-edit pills for each highlight (de-overlapped)
                  for (final layout in pillLayouts) _buildHighlightPill(layout),

                  // Floating zoom controls (top-right)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Material(
                      color: chipPaper,
                      elevation: 3,
                      shadowColor: const Color(0x33241E30),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E0EB)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ZoomButton(
                              icon: Icons.zoom_in,
                              tooltip: 'Zoom in',
                              onTap: () => _zoomCenter(1.25),
                            ),
                            const SizedBox(height: 2),
                            _ZoomButton(
                              icon: Icons.zoom_out,
                              tooltip: 'Zoom out',
                              onTap: () => _zoomCenter(0.8),
                            ),
                            if (_scale != 1 || _tx != 0 || _ty != 0) ...[
                              const SizedBox(height: 2),
                              _ZoomButton(
                                icon: Icons.restart_alt,
                                tooltip: 'Reset zoom',
                                color: chipAccent,
                                onTap: () => setState(() {
                                  _tx = 0;
                                  _ty = 0;
                                  _scale = 1;
                                }),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHighlightPill(_PillLayout layout) {
    final h = layout.highlight;
    final isSelected = h.id == widget.selectedHighlightId;
    final assignedMembers = [
      for (final pid in h.assignees)
        if (widget.members.any((m) => m.id == pid)) pid,
    ];

    return Positioned(
      left: layout.left,
      top: layout.top,
      child: GestureDetector(
        onTap: () {
          if (widget.activeTool is EraseTool) {
            widget.onDeleteHighlight(h.id);
          } else {
            widget.onSelectHighlight(h.id);
          }
        },
        child: Container(
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: chipPaper,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isSelected ? chipAccent : layout.borderColor,
              width: isSelected ? 2 : 1.6,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2E241E30),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (h.role == HighlightRole.total)
                _roleBadge(
                  'TOTAL',
                  const Color(0x1FF43F5E),
                  const Color(0xFFBE123C),
                )
              else if (h.role == HighlightRole.tip)
                _roleBadge(
                  'TIP',
                  chipTint,
                  chipAccentDark,
                )
              else if (h.role == HighlightRole.subtotal)
                _roleBadge(
                  'SUB',
                  const Color(0xFFE2E8F0),
                  const Color(0xFF475569),
                )
              else if (assignedMembers.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final pid in assignedMembers)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(right: 2),
                          decoration: BoxDecoration(
                            color: _memberColor(pid),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0x26000000),
                              width: 0.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              if (h.ocrStatus == HighlightOcrStatus.pending)
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: chipAccent,
                  ),
                )
              else if (h.amount != null)
                Text(
                  formatReceiptCurrency(h.amount, widget.currency),
                  style: const TextStyle(
                    color: chipInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                const Text(
                  '? Tap',
                  style: TextStyle(
                    color: chipAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (h.role == HighlightRole.item &&
                  assignedMembers.length > 1) ...[
                const SizedBox(width: 4),
                Text(
                  switch (h.splitMode) {
                    ItemSplitMode.equal => '÷${assignedMembers.length}',
                    ItemSplitMode.ratio => 'ratio',
                    ItemSplitMode.exact => 'custom',
                  },
                  style: const TextStyle(
                    color: chipMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleBadge(String label, Color bg, Color fg) => Container(
    margin: const EdgeInsets.only(right: 4),
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: fg,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
    ),
  );
}

class _PillLeaderPainter extends CustomPainter {
  const _PillLeaderPainter({required this.layouts});

  final List<_PillLayout> layouts;

  @override
  void paint(Canvas canvas, Size size) {
    for (final item in layouts) {
      final pillMidY = item.top + 13;
      if ((pillMidY - item.anchor.dy).abs() < 5) continue;
      final paint = Paint()
        ..color = item.borderColor.withValues(alpha: 0.65)
        ..strokeWidth = 1.25
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(item.anchor, Offset(item.left, pillMidY), paint);
    }
  }

  @override
  bool shouldRepaint(_PillLeaderPainter oldDelegate) =>
      oldDelegate.layouts != layouts;
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = chipInk,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: SizedBox(
        width: 32,
        height: 32,
        child: Icon(icon, size: 18, color: color),
      ),
    ),
  );
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x336243A6);
    const step = 20.0;
    for (var x = 0.0; x < size.width; x += step) {
      for (var y = 0.0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter oldDelegate) => false;
}

class _HighlightPainter extends CustomPainter {
  const _HighlightPainter({
    required this.highlights,
    required this.detectedPrices,
    required this.selectedId,
    required this.draftStroke,
  });

  final List<ReceiptHighlight> highlights;
  final List<DetectedPrice> detectedPrices;
  final String? selectedId;
  final HighlightStroke? draftStroke;

  void _drawStroke(
    Canvas canvas,
    Size size,
    HighlightStroke stroke, {
    bool isSelected = false,
  }) {
    if (stroke.points.isEmpty) return;
    final paint = Paint()
      ..color = stroke.color.withValues(alpha: isSelected ? 0.52 : 0.38)
      ..strokeWidth = max(5.0, stroke.widthRatio * size.width)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    final first = stroke.points.first;
    path.moveTo(first.x * size.width, first.y * size.height);
    if (stroke.points.length == 1) {
      path.lineTo(first.x * size.width + 0.5, first.y * size.height);
    } else {
      for (var i = 1; i < stroke.points.length; i++) {
        final pt = stroke.points[i];
        path.lineTo(pt.x * size.width, pt.y * size.height);
      }
    }
    canvas.drawPath(path, paint);
  }

  void _drawDashedRect(Canvas canvas, Rect rect, Paint paint) {
    const dash = 3.0;
    const gap = 3.0;
    void drawEdge(Offset a, Offset b) {
      final total = (b - a).distance;
      final dir = (b - a) / max(1e-6, total);
      var dist = 0.0;
      while (dist < total) {
        final end = min(total, dist + dash);
        canvas.drawLine(a + dir * dist, a + dir * end, paint);
        dist += dash + gap;
      }
    }

    drawEdge(rect.topLeft, rect.topRight);
    drawEdge(rect.topRight, rect.bottomRight);
    drawEdge(rect.bottomRight, rect.bottomLeft);
    drawEdge(rect.bottomLeft, rect.topLeft);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle dotted guides around detected prices
    final guidePaint = Paint()
      ..color = const Color(0x476243A6)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (final dp in detectedPrices) {
      _drawDashedRect(
        canvas,
        Rect.fromLTWH(
          dp.box.x * size.width - 2,
          dp.box.y * size.height - 2,
          dp.box.width * size.width + 4,
          dp.box.height * size.height + 4,
        ),
        guidePaint,
      );
    }

    for (final h in highlights) {
      final isSelected = h.id == selectedId;
      for (final stroke in h.strokes) {
        _drawStroke(canvas, size, stroke, isSelected: isSelected);
      }
      if (isSelected) {
        canvas.drawRect(
          Rect.fromLTWH(
            h.box.x * size.width,
            h.box.y * size.height,
            h.box.width * size.width,
            h.box.height * size.height,
          ),
          Paint()
            ..color = chipAccent
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke,
        );
      }
    }

    if (draftStroke != null) {
      _drawStroke(canvas, size, draftStroke!);
    }
  }

  @override
  bool shouldRepaint(_HighlightPainter oldDelegate) =>
      oldDelegate.highlights != highlights ||
      oldDelegate.detectedPrices != detectedPrices ||
      oldDelegate.selectedId != selectedId ||
      oldDelegate.draftStroke != draftStroke;
}
