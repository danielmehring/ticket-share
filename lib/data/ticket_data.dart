import 'dart:convert';
import 'dart:typed_data';

class TicketData {
  const TicketData({
    this.code,
    this.imagePaths = const [],
    this.videoPaths = const [],
    this.iconPaths = const [],
    this.texts = const {},
    this.dates = const {},
  });

  /// Raw bytes of the scanned Aztec code.
  final Uint8List? code;

  /// One entry per image slot; `null` means the slot is empty.
  final List<String?> imagePaths;

  /// One entry per video slot; `null` means the slot is empty.
  final List<String?> videoPaths;

  /// One SVG file per icon slot; `null` means the slot is empty.
  final List<String?> iconPaths;

  /// Text field values keyed by field id.
  final Map<String, String> texts;

  /// Date field values keyed by field id.
  final Map<String, DateTime> dates;

  factory TicketData.fromJson(Map<String, dynamic> json) {
    final code = json['code'] as String?;
    return TicketData(
      code: code == null ? null : base64Decode(code),
      imagePaths: List<String?>.from(json['imagePaths'] as List? ?? const []),
      videoPaths: List<String?>.from(json['videoPaths'] as List? ?? const []),
      iconPaths: List<String?>.from(json['iconPaths'] as List? ?? const []),
      texts: Map<String, String>.from(json['texts'] as Map? ?? const {}),
      dates: {
        for (final MapEntry(:key, :value)
            in (json['dates'] as Map? ?? const {}).entries)
          key as String: DateTime.parse(value as String),
      },
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code == null ? null : base64Encode(code!),
    'imagePaths': imagePaths,
    'videoPaths': videoPaths,
    'iconPaths': iconPaths,
    'texts': texts,
    'dates': {
      for (final MapEntry(:key, :value) in dates.entries)
        key: value.toIso8601String(),
    },
  };
}
