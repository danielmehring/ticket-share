import 'package:flutter/widgets.dart';

import '../ticket_service.dart';
import 'gvm_ticket_page.dart';

class GvmService extends TicketService {
  const GvmService();

  @override
  String get id => 'gvm';

  @override
  String get name => 'GVM';

  // TODO: real image count and fields.
  @override
  int get imageCount => 2;

  // TODO: real image sizes.
  @override
  Size imageSize(int index) => const Size(1080, 1080);

  @override
  List<TicketTextField> get textFields => [
    TicketTextField(id: 'name', label: (l10n) => l10n.fieldName),
  ];

  @override
  Widget ticketPage() => GvmTicketPage(service: this);
}
