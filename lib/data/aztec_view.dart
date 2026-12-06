import 'dart:typed_data';

import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';

/// Draws [data] as an Aztec code.
class AztecView extends StatelessWidget {
  const AztecView({super.key, required this.data, this.size = 280});

  final Uint8List data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: CustomPaint(size: Size.square(size), painter: _AztecPainter(data)),
    );
  }
}

class _AztecPainter extends CustomPainter {
  _AztecPainter(this.data);

  final Uint8List data;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final elements = Barcode.aztec().makeBytes(
      data,
      width: size.width,
      height: size.height,
    );
    for (final element in elements) {
      if (element is BarcodeBar && element.black) {
        canvas.drawRect(
          Rect.fromLTWH(
            element.left,
            element.top,
            element.width,
            element.height,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_AztecPainter oldDelegate) => oldDelegate.data != data;
}
