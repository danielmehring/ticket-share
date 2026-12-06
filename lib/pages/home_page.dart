import 'package:flutter/material.dart';

import '../app.dart';
import '../services/registry.dart';
import 'edit_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(appTitle)),
      body: ListView(
        children: [
          for (final service in ticketServices)
            ListTile(
              title: Text(service.name),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EditPage(service: service),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => service.ticketPage()),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
