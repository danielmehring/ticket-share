import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';

/// A text field the user fills out for a service.
class TicketTextField {
  const TicketTextField({required this.id, required this.label});

  /// Key under which the value is stored.
  final String id;
  final String Function(AppLocalizations l10n) label;
}

/// A date field the user picks for a service.
class TicketDateField {
  const TicketDateField({required this.id, required this.label});

  /// Key under which the value is stored.
  final String id;
  final String Function(AppLocalizations l10n) label;
}

/// A ticket service module. Each service lives in its own folder under
/// `lib/services/` and is registered in `registry.dart`.
abstract class TicketService {
  const TicketService();

  String get id;
  String get name;

  /// Number of image slots shown on the edit page (Image 1, Image 2, ...).
  int get imageCount;

  /// Pixel size of the image in slot [index]. Used to draw an empty slot's
  /// placeholder box with the same aspect ratio as the real image.
  Size imageSize(int index);

  /// Number of video slots shown on the edit page (Video 1, Video 2, ...).
  /// Separate from the image slots. Defaults to none.
  int get videoCount => 0;

  /// Pixel size of the video in slot [index]. Used to draw an empty slot's
  /// placeholder box with the same aspect ratio as the real video.
  Size videoSize(int index) => const Size(1080, 1920);

  /// Number of SVG icon slots shown on the edit page (Icon 1, Icon 2, ...).
  /// Separate from the image slots. Defaults to none.
  int get iconCount => 0;

  /// Text fields shown on the edit page.
  List<TicketTextField> get textFields;

  /// Date fields shown on the edit page. Defaults to none.
  List<TicketDateField> get dateFields => const [];

  /// The page that shows the ticket. Each service has its own so it can
  /// look different.
  Widget ticketPage();
}
