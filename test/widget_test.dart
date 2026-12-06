import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:qrticketshare/app.dart';

void main() {
  testWidgets('Home page lists services with edit and arrow icons', (
    tester,
  ) async {
    await tester.pumpWidget(const QrTicketShareApp());

    expect(find.text('QR Ticket Share'), findsOneWidget);
    expect(find.text('GVM'), findsOneWidget);
    expect(find.text('BBÖ'), findsOneWidget);
    expect(find.byIcon(Icons.edit), findsNWidgets(2));
    expect(find.byIcon(Icons.chevron_right), findsNWidgets(2));
  });
}
