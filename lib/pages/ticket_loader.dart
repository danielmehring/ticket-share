import 'package:flutter/material.dart';

import '../data/ticket_data.dart';
import '../data/ticket_store.dart';
import '../services/ticket_service.dart';

/// Loads the saved ticket data of [service] and hands it to [builder].
/// Shows a spinner while loading and the error if loading fails.
class TicketLoader extends StatelessWidget {
  const TicketLoader({super.key, required this.service, required this.builder});

  final TicketService service;
  final Widget Function(BuildContext context, TicketData data) builder;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<TicketData>(
      future: TicketStore.instance.load(service.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('${snapshot.error}'));
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return builder(context, data);
      },
    );
  }
}
