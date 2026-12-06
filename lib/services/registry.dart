import 'bbo/bbo_service.dart';
import 'gvm/gvm_service.dart';
import 'ticket_service.dart';

const List<TicketService> ticketServices = [GvmService(), BboService()];
