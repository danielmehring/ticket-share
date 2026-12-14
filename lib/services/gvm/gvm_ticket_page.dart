import 'dart:io';

import 'package:flutter/material.dart';

import '../../data/aztec_view.dart';
import '../../l10n/app_localizations.dart';
import '../../pages/image_placeholder.dart';
import '../../pages/ticket_loader.dart';
import 'gvm_service.dart';

/// GVM color palette. Use [GvmColors.of] to pick light/dark by the
/// system setting.
class GvmColors {
  const GvmColors({
    required this.bgNav,
    required this.heading1,
    required this.backColor,
    required this.highlightPill,
    required this.inactiveNav,
    required this.home,
  });

  /// Background of app bar and bottom nav.
  final Color bgNav;

  /// App bar title and selected nav item.
  final Color heading1;

  /// App bar back arrow.
  final Color backColor;

  /// Pill behind the selected nav item.
  final Color highlightPill;

  /// Unselected nav items.
  final Color inactiveNav;

  /// Home nav item.
  final Color home;

  static const dark = GvmColors(
    bgNav: Color(0xFF171A1F),
    heading1: Color(0xFFE2E4F0),
    backColor: Color(0xFFA0C0FF),
    highlightPill: Color(0xFF003C82),
    inactiveNav: Color(0xFF888A94),
    home: Color(0xFFE8E8E9),
  );

  // TODO: verify against real GVM light theme.
  static const light = GvmColors(
    bgNav: Color(0xFFF7F8FC),
    heading1: Color(0xFF1A1C24),
    backColor: Color(0xFF0050B4),
    highlightPill: Color(0xFFD6E3FF),
    inactiveNav: Color(0xFF5F6168),
    home: Color(0xFF1B1B1F),
  );

  /// Follows the device's dark mode setting. The app has no `darkTheme`,
  /// so `Theme.of(context).brightness` would always be light.
  static GvmColors of(BuildContext context) =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark
      ? dark
      : light;
}

class GvmTicketPage extends StatelessWidget {
  const GvmTicketPage({super.key, required this.service});

  final GvmService service;

  @override
  Widget build(BuildContext context) {
    final colors = GvmColors.of(context);

    // Page-local theme so the body matches the system brightness too.
    return Theme(
      data: ThemeData(brightness: MediaQuery.platformBrightnessOf(context)),
      // Builder so descendants read the theme above, not the app's.
      child: Builder(builder: (context) => _buildScaffold(context, colors)),
    );
  }

  Widget _buildScaffold(BuildContext context, GvmColors colors) {
    return Scaffold(
      appBar: AppBar(
        title: Text(service.name),
        backgroundColor: colors.bgNav,
        foregroundColor: colors.heading1,
        // Keep the flat color when content scrolls under it (no M3 tint).
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: colors.backColor),
      ),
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
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: colors.bgNav,
          surfaceTintColor: Colors.transparent,
          indicatorColor: colors.highlightPill,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: states.contains(WidgetState.selected)
                  ? colors.heading1
                  : colors.inactiveNav,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? colors.heading1
                  : colors.inactiveNav,
            ),
          ),
        ),
        child: NavigationBar(
          // Destination 0 is home (leaves the page); tickets is selected.
          selectedIndex: 1,
          onDestinationSelected: (i) {
            if (i == 0) Navigator.maybePop(context);
          },
          // TODO: real destinations
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: colors.home),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.confirmation_number_outlined),
              selectedIcon: Icon(Icons.confirmation_number),
              label: 'Tickets',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Account',
            ),
          ],
        ),
      ),
    );
  }
}
