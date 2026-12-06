import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/ticket_service.dart';
import 'text_placeholder.dart';
import 'ticket_loader.dart';

/// Value of text field [id] of [service]'s saved ticket, drawn with [style],
/// or a bordered "Text - id" placeholder in the same style if that field
/// isn't set yet. Loads the ticket data itself, so it can be used anywhere.
class TicketText extends StatelessWidget {
  const TicketText({
    super.key,
    required this.service,
    required this.id,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final TicketService service;

  /// Id of the [TicketTextField] whose value is shown.
  final String id;

  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return TicketLoader(
      service: service,
      builder: (context, data) => switch (data.texts[id]) {
        final text? when text.isNotEmpty => _text(text),
        _ => TextPlaceholder(
          AppLocalizations.of(context).textPlaceholder(id),
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        ),
      },
    );
  }

  Widget _text(String text) => Text(
    text,
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
  );
}
