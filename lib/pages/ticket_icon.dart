import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/app_localizations.dart';
import '../services/ticket_service.dart';
import 'ticket_loader.dart';

/// SVG icon [index] of [service]'s saved ticket, drawn like an [Icon]:
/// a [size] by [size] square, by default the surrounding [IconTheme]'s size.
/// It is painted in [color], by default the surrounding [IconTheme]'s color
/// (e.g. the selected color in a navigation bar). Shows a bordered "Icon - n" placeholder of the same
/// size if that icon isn't set yet. Loads the ticket data itself, so it can
/// be used anywhere.
class TicketIcon extends StatelessWidget {
  const TicketIcon({
    super.key,
    required this.service,
    required this.index,
    this.size,
    this.color,
  });

  final TicketService service;
  final int index;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final size = this.size ?? IconTheme.of(context).size ?? 24;
    final color = this.color ?? IconTheme.of(context).color;
    return SizedBox.square(
      dimension: size,
      child: TicketLoader(
        service: service,
        builder: (context, data) => switch (index < data.iconPaths.length
            ? data.iconPaths[index]
            : null) {
          final path? => SvgPicture.file(
            File(path),
            width: size,
            height: size,
            colorFilter: color == null
                ? null
                : ColorFilter.mode(color, BlendMode.srcIn),
          ),
          null => _IconPlaceholder(
            label: AppLocalizations.of(context).iconPlaceholder(index + 1),
          ),
        },
      ),
    );
  }
}

/// Bordered square with a small label scaled down to fit, like
/// [ImagePlaceholder] but for icon sizes.
class _IconPlaceholder extends StatelessWidget {
  const _IconPlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: theme.textTheme.titleMedium),
        ),
      ),
    );
  }
}
