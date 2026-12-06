import 'dart:io';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/ticket_service.dart';
import 'image_placeholder.dart';
import 'ticket_loader.dart';

/// Image [index] of [service]'s saved ticket, or a placeholder if that image
/// isn't set yet. Loads the ticket data itself, so it can be used anywhere.
///
/// Takes the width it's given, so inside a Row wrap it in a SizedBox or
/// Expanded.
class TicketImage extends StatelessWidget {
  const TicketImage({super.key, required this.service, required this.index});

  final TicketService service;
  final int index;

  @override
  Widget build(BuildContext context) {
    return TicketLoader(
      service: service,
      builder: (context, data) => switch (index < data.imagePaths.length
          ? data.imagePaths[index]
          : null) {
        final path? => Image.file(File(path)),
        null => ImagePlaceholder(
          size: service.imageSize(index),
          label: AppLocalizations.of(context).imagePlaceholder(index + 1),
        ),
      },
    );
  }
}
