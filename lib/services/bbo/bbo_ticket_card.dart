import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qrticketshare/l10n/app_localizations.dart';
import 'package:qrticketshare/pages/ticket_date.dart';
import 'package:qrticketshare/pages/text_placeholder.dart';
import 'package:qrticketshare/pages/ticket_text.dart';
import 'package:qrticketshare/services/bbo/bbo_colors.dart';
import 'package:qrticketshare/services/bbo/bbo_service.dart';

class BboTicketCard extends StatelessWidget {
  const BboTicketCard({super.key, required this.service, this.onShowTicket});

  final BboService service;
  final VoidCallback? onShowTicket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      color: Colors.white, // white
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TicketDate(
                      service: service,
                      id: "validFrom",
                      builder: (context, date) {
                        if (date != null) {
                          return _DateBadge(date: date);
                        } else {
                          return SizedBox.shrink();
                        }
                      },
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TicketText(
                            service: service,
                            id: 'ticketName',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppLocalizations.of(context).bboPassenger,
                            style: TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          TicketText(
                            service: service,
                            id: 'ticketType',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          _ValidityLine(
                            service: service,
                            id: 'validFrom',
                            text: AppLocalizations.of(context).obbValidFrom,
                          ),
                          _ValidityLine(
                            service: service,
                            id: 'validUntil',
                            text: AppLocalizations.of(context).obbValidTo,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, indent: 20, endIndent: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                const Spacer(),
                _FooterLink(
                  label: 'Show ticket', // TODO: l10n
                  onTap: onShowTicket,
                  bold: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Date field [id] put into [text], e.g. "valid 1 Oct. 2026", or an outlined
/// placeholder with the field id if the date isn't set yet.
class _ValidityLine extends StatelessWidget {
  const _ValidityLine({
    required this.service,
    required this.id,
    required this.text,
  });

  final BboService service;
  final String id;
  final String Function(String date) text;

  static const _style = TextStyle(fontSize: 12);

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return TicketDate(
      service: service,
      id: id,
      builder: (context, date) => switch (date) {
        final date? => Text(text(_format(date, locale)), style: _style),
        null => TextPlaceholder(text(id), style: _style),
      },
    );
  }

  /// "1 Oct. 2026". The month gets a dot unless the locale's short month
  /// already has one (German "Okt.").
  static String _format(DateTime date, String locale) {
    final month = DateFormat.MMM(locale).format(date);
    return '${date.day} ${month.endsWith('.') ? month : '$month.'} '
        '${date.year}';
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final label = DateUtils.isSameDay(date, DateTime.now())
        ? 'Today' // TODO: l10n
        : DateFormat.E(locale).format(date);

    return Container(
      width: 56,
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: BboColors.primary,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${date.day}',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            DateFormat.MMM(locale).format(date).toUpperCase(),
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall,
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _JourneyLine extends StatelessWidget {
  const _JourneyLine({
    required this.departure,
    required this.arrival,
    required this.line,
  });

  final DateTime departure;
  final DateTime arrival;
  final String line;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final minutes = arrival.difference(departure).inMinutes;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Time(departure),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                line,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                // TODO: l10n
                'Duration: ${minutes.toString().padLeft(2, '0')}min',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        _Time(arrival),
      ],
    );
  }
}

/// "11:04" with the hour bold.
class _Time extends StatelessWidget {
  const _Time(this.time);

  final DateTime time;

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: two(time.hour),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: ':${two(time.minute)}'),
        ],
      ),
      style: Theme.of(context).textTheme.titleLarge,
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, this.onTap, this.bold = false});

  final String label;
  final VoidCallback? onTap;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Text(
          '$label ›',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
