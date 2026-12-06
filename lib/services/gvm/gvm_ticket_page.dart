import 'dart:io';

import 'package:flutter/material.dart';

import '../../data/aztec_view.dart';
import '../../l10n/app_localizations.dart';
import '../../pages/image_placeholder.dart';
import '../../pages/ticket_loader.dart';
import 'gvm_service.dart';

/// GVM dark mode colors.
abstract final class GvmDarkColors {
  static const bgNav = Color(0xFF171A1F);
  static const heading1 = Color(0xFFE2E4F0);
  static const backColor = Color(0xFFA0C0FF);
  static const highlightPill = Color(0xFF003C82);
  static const inactiveNav = Color(0xFF888A94);
  static const home = Color(0xFFE8E8E9);
}

class GvmTicketPage extends StatelessWidget {
  const GvmTicketPage({super.key, required this.service});

  final GvmService service;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(service.name)),
      body: TicketLoader(
        service: service,
        builder: (context, data) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (data.code != null) Center(child: AztecView(data: data.code!)),
            for (final field in service.textFields)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  switch (data.texts[field.id]?.trim()) {
                    final text? when text.isNotEmpty => text,
                    _ => field.label(AppLocalizations.of(context)),
                  },
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            for (var i = 0; i < service.imageCount; i++)
              switch (i < data.imagePaths.length ? data.imagePaths[i] : null) {
                final path? => Image.file(File(path)),
                null => ImagePlaceholder(
                  size: service.imageSize(i),
                  label: AppLocalizations.of(context).imagePlaceholder(i + 1),
                ),
              },
          ],
        ),
      ),
    );
  }
}
