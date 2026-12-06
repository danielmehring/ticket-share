import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../l10n/app_localizations.dart';

const _formats = [BarcodeFormat.aztec];

Uint8List? _bytesOf(Barcode barcode) {
  return switch (barcode.rawDecodedBytes) {
    DecodedBarcodeBytes(:final bytes) => bytes,
    DecodedVisionBarcodeBytes(:final bytes, :final rawBytes) =>
      bytes ?? rawBytes,
    null => null,
  };
}

/// Opens the camera and returns the raw bytes of the scanned Aztec code.
Future<Uint8List?> scanAztecWithCamera(BuildContext context) {
  return Navigator.of(
    context,
  ).push<Uint8List>(MaterialPageRoute(builder: (_) => const _ScanPage()));
}

class _ScanPage extends StatefulWidget {
  const _ScanPage();

  @override
  State<_ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<_ScanPage> {
  final _controller = MobileScannerController(formats: _formats);
  bool _done = false;

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final barcode in capture.barcodes) {
      final bytes = _bytesOf(barcode);
      if (bytes != null) {
        _done = true;
        Navigator.of(context).pop(bytes);
        return;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).scan)),
      body: MobileScanner(controller: _controller, onDetect: _onDetect),
    );
  }
}

/// Lets the user pick an image from the gallery and returns the raw bytes of
/// the Aztec code found in it.
Future<Uint8List?> readAztecFromGalleryImage() async {
  final image = await ImagePicker().pickImage(source: ImageSource.gallery);
  if (image == null) return null;

  final controller = MobileScannerController(autoStart: false);
  try {
    final capture = await controller.analyzeImage(
      image.path,
      formats: _formats,
    );
    for (final barcode in capture?.barcodes ?? const <Barcode>[]) {
      final bytes = _bytesOf(barcode);
      if (bytes != null) return bytes;
    }
    return null;
  } finally {
    await controller.dispose();
  }
}

/// Lets the user pick one image from the gallery and returns its file path.
Future<String?> pickImage() async {
  final image = await ImagePicker().pickImage(source: ImageSource.gallery);
  return image?.path;
}

/// Lets the user pick one video (e.g. mp4) from the gallery and returns its
/// file path.
Future<String?> pickVideo() async {
  final video = await ImagePicker().pickVideo(source: ImageSource.gallery);
  return video?.path;
}

/// Lets the user pick one SVG file and returns its file path.
Future<String?> pickSvg() async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: ['svg'],
  );
  return file?.path;
}
