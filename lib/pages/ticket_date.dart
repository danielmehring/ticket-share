import 'package:flutter/material.dart';

import '../services/ticket_service.dart';
import 'ticket_loader.dart';

/// Hands the value of date field [id] of [service]'s saved ticket to
/// [builder] as a [DateTime], or `null` if that field isn't set yet. Loads
/// the ticket data itself, so it can be used anywhere.
class TicketDate extends StatelessWidget {
  const TicketDate({
    super.key,
    required this.service,
    required this.id,
    required this.builder,
  });

  final TicketService service;

  /// Id of the [TicketDateField] whose value is passed on.
  final String id;

  final Widget Function(BuildContext context, DateTime? date) builder;

  @override
  Widget build(BuildContext context) {
    return TicketLoader(
      service: service,
      builder: (context, data) => builder(context, data.dates[id]),
    );
  }
}
