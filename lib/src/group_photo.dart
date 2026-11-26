import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

import 'app_ui.dart';

Future<String?> cropGroupPhoto(BuildContext context, String image) =>
    chipPush<String>(context, _GroupPhotoCrop(image: image));

class _GroupPhotoCrop extends StatefulWidget {
  const _GroupPhotoCrop({required this.image});
  final String image;

  @override
  State<_GroupPhotoCrop> createState() => _GroupPhotoCropState();
}

class _GroupPhotoCropState extends State<_GroupPhotoCrop> {
  final _crop = GlobalKey();
  late final _source = Uri.parse(widget.image).data!.contentAsBytes();
  bool _saving = false;

  Future<void> _save() async {
    final boundary = _crop.currentContext?.findRenderObject();
    if (_saving || boundary is! RenderRepaintBoundary) return;
    setState(() => _saving = true);
    try {
      final image = await boundary.toImage(
        pixelRatio: min(2, 800 / boundary.size.width),
      );
      try {
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        if (png == null || !mounted) return;
        Navigator.pop(
          context,
          Uri.dataFromBytes(
            png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
            mimeType: 'image/png',
          ).toString(),
        );
      } finally {
        image.dispose();
      }
    } catch (_) {
      if (mounted) await chipNotice(context, 'Could not crop the image.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF171717);
    return Scaffold(
      backgroundColor: background,
      appBar: ChipHeader(
        color: background,
        back: true,
        trailing: ChipHeaderAction('SAVE', _saving ? null : _save),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Move and scale photo to fit',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, dimensions) {
                final width = min(
                  dimensions.maxWidth * .8,
                  dimensions.maxHeight * 1.6,
                );
                return Center(
                  child: SizedBox(
                    width: width,
                    height: width * 9 / 16,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        RepaintBoundary(
                          key: _crop,
                          child: InteractiveViewer(
                            minScale: 1,
                            maxScale: 5,
                            child: Image.memory(
                              _source,
                              fit: BoxFit.cover,
                              frameBuilder:
                                  (context, child, frame, synchronous) =>
                                      frame == null
                                      ? const Center(
                                          child: CircularProgressIndicator(),
                                        )
                                      : child,
                            ),
                          ),
                        ),
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
