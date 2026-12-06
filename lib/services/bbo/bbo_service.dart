import 'package:flutter/widgets.dart';

import '../ticket_service.dart';
import 'bbo_ticket_page.dart';

class BboService extends TicketService {
  const BboService();

  @override
  String get id => 'bbo';

  @override
  String get name => 'BBÖ';

  @override
  int get imageCount => 3;

  @override
  Size imageSize(int index) => const Size(1080, 1080);

  @override
  int get iconCount => 1;

  @override
  List<TicketTextField> get textFields => [
    TicketTextField(id: 'ticketName', label: (l10n) => l10n.fieldTicketName),
    TicketTextField(id: 'ticketType', label: (l10n) => l10n.fieldTicketType),
    TicketTextField(
      id: 'bottomDisclaimer',
      label: (l10n) => l10n.fieldBottomDisclaimer,
    ),
  ];

  @override
  List<TicketDateField> get dateFields => [
    TicketDateField(id: 'validFrom', label: (l10n) => l10n.fieldValidFrom),
    TicketDateField(id: 'validUntil', label: (l10n) => l10n.fieldValidUntil),
  ];

  @override
  Widget ticketPage() => BboTicketPage(service: this);
}
