// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get save => 'Save';

  @override
  String get scan => 'Scan';

  @override
  String get pick => 'Pick';

  @override
  String get replace => 'Replace';

  @override
  String imageN(int index) {
    return 'Image $index';
  }

  @override
  String get fieldName => 'Name';

  @override
  String get fieldValidFrom => 'Valid from';

  @override
  String get fieldValidUntil => 'Valid until';

  @override
  String get fieldTicketName => 'Ticket name';

  @override
  String get fieldTicketType => 'Ticket type';

  @override
  String get fieldBottomDisclaimer => 'Bottom disclaimer';

  @override
  String imagePlaceholder(int index) {
    return 'Image - $index';
  }

  @override
  String videoN(int index) {
    return 'Video $index';
  }

  @override
  String videoPlaceholder(int index) {
    return 'Video - $index';
  }

  @override
  String iconN(int index) {
    return 'Icon $index';
  }

  @override
  String iconPlaceholder(int index) {
    return 'Icon - $index';
  }

  @override
  String textPlaceholder(String id) {
    return 'Text - $id';
  }

  @override
  String get bboPassenger => 'Me';

  @override
  String obbValidFrom(String date) {
    return 'valid $date';
  }

  @override
  String obbValidTo(String date) {
    return 'until $date';
  }
}
