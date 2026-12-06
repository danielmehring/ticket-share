import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:qrticketshare/data/ticket_data.dart';

void main() {
  test('TicketData JSON round-trip keeps binary bytes exact', () {
    final data = TicketData(
      code: Uint8List.fromList([0, 255, 128, 1, 2]),
      imagePaths: const ['/a.jpg', null, '/b.png'],
      texts: const {'name': 'Max'},
    );
    final restored = TicketData.fromJson(
      jsonDecode(jsonEncode(data.toJson())) as Map<String, dynamic>,
    );

    expect(restored.code, [0, 255, 128, 1, 2]);
    expect(restored.imagePaths, ['/a.jpg', null, '/b.png']);
    expect(restored.texts, {'name': 'Max'});
  });

  test('TicketData without code', () {
    final restored = TicketData.fromJson(const TicketData().toJson());
    expect(restored.code, isNull);
  });
}
