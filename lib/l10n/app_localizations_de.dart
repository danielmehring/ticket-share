// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get save => 'Speichern';

  @override
  String get scan => 'Scannen';

  @override
  String get pick => 'Auswählen';

  @override
  String get replace => 'Ersetzen';

  @override
  String imageN(int index) {
    return 'Bild $index';
  }

  @override
  String get fieldName => 'Name';

  @override
  String get fieldValidFrom => 'Gültig ab';

  @override
  String get fieldValidUntil => 'Gültig bis';

  @override
  String get fieldTicketName => 'Ticketname';

  @override
  String get fieldTicketType => 'Tickettyp';

  @override
  String get fieldBottomDisclaimer => 'Hinweis unten';

  @override
  String imagePlaceholder(int index) {
    return 'Bild - $index';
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
  String get bboPassenger => 'Mich';

  @override
  String obbValidFrom(String date) {
    return 'gültig $date';
  }

  @override
  String obbValidTo(String date) {
    return 'bis $date';
  }
}
