import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qrticketshare/pages/ticket_icon.dart';
import 'package:qrticketshare/pages/ticket_text.dart';
import 'package:qrticketshare/services/bbo/bbo_colors.dart';
import 'package:qrticketshare/services/bbo/bbo_ticket_card.dart';

import '../../pages/ticket_image.dart';
import 'bbo_service.dart';

class BboTicketPage extends StatefulWidget {
  const BboTicketPage({super.key, required this.service});

  final BboService service;

  @override
  State<BboTicketPage> createState() => _BboTicketPageState();
}

class _BboTicketPageState extends State<BboTicketPage>
    with SingleTickerProviderStateMixin {
  /// Height of the "open" state, as a fraction of the screen. Dragging can
  /// only move the sheet between this and full screen; closing is done via
  /// the X button (or the back button).
  static const _peekSize = 0.9;
  static const _animDuration = Duration(milliseconds: 300);

  final _sheet = DraggableScrollableController();

  /// Selected bottom nav destination.
  int _tab = 0;

  /// Slides the sheet in/out. 0 = hidden, 1 = shown.
  late final _slide = AnimationController(vsync: this, duration: _animDuration);

  @override
  void dispose() {
    _slide.dispose();
    _sheet.dispose();
    super.dispose();
  }

  double get _size => _sheet.isAttached ? _sheet.size : _peekSize;

  /// 0 = at peek height, 1 = fully expanded.
  double get _expansion =>
      ((_size - _peekSize) / (1 - _peekSize)).clamp(0.0, 1.0);

  void _openSheet() => _slide.forward();

  void _closeSheet() => _slide.reverse();

  @override
  Widget build(BuildContext context) {
    final service = widget.service;

    return ListenableBuilder(
      listenable: _slide,
      // Back button closes the sheet first instead of leaving the page.
      builder: (context, child) => PopScope(
        canPop: _slide.isDismissed,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _closeSheet();
        },
        child: child!,
      ),
      // The Stack sits *outside* the Scaffold so the sheet can cover the
      // AppBar and the status bar when fully expanded.
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false, // back lives in the nav bar
              backgroundColor: Colors.white,

              // Stays white when content scrolls under it (no M3 tint).
              surfaceTintColor: Colors.transparent,
              title: Text("Tickets"),
            ),
            // IndexedStack keeps each tab alive, so the ticket isn't
            // reloaded when switching back.
            body: IndexedStack(
              index: _tab,
              children: [
                _buildTicketTab(context),
                const Center(child: Text('Tab 2')), // TODO: tab 2 content
                const Center(child: Text('Tab 3')), // TODO: tab 3 content
                const Center(child: Text('Tab 4')), // TODO: tab 3 content
              ],
            ),
            bottomNavigationBar: NavigationBarTheme(
              // No pill behind the selected item; only icon + label colored.
              data: NavigationBarThemeData(
                indicatorColor: Colors.transparent,
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                labelTextStyle: WidgetStateProperty.resolveWith(
                  (states) => TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: states.contains(WidgetState.selected)
                        ? BboColors.primary
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                // SvgIcon picks this color up too.
                iconTheme: WidgetStateProperty.resolveWith(
                  (states) => IconThemeData(
                    color: states.contains(WidgetState.selected)
                        ? BboColors.primary
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),

              child: NavigationBar(
                // Destination 0 is the back button, so tabs start at 1.
                selectedIndex: _tab + 1,
                onDestinationSelected: (i) => i == 0
                    ? Navigator.maybePop(context)
                    : setState(() => _tab = i - 1),
                // TODO: real destinations
                destinations: [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    label: 'Start',
                  ),
                  NavigationDestination(
                    icon: TicketIcon(service: service, index: 0),
                    selectedIcon: TicketIcon(service: service, index: 0),
                    label: 'Tickets',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.toggle_off_outlined),
                    selectedIcon: Icon(Icons.toggle_off_outlined),
                    label: 'Simply Go',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.sell_outlined),
                    selectedIcon: Icon(Icons.sell),
                    label: 'Products',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Account',
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(child: _buildScrim()),
          ListenableBuilder(
            listenable: _slide,
            // Removed while hidden, so it reopens at peek height.
            builder: (context, child) =>
                _slide.isDismissed ? const SizedBox.shrink() : child!,
            child: SlideTransition(
              position: _slide.drive(
                Tween(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).chain(CurveTween(curve: Curves.easeOutCubic)),
              ),
              child: DraggableScrollableSheet(
                controller: _sheet,
                initialChildSize: _peekSize,
                minChildSize: _peekSize, // can't be dragged closed
                maxChildSize: 1,
                snap: true,
                builder: _buildSheet,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketTab(BuildContext context) {
    final theme = Theme.of(context);
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              indicatorSize: TabBarIndicatorSize.tab, // full-width underline
              indicatorWeight: 2,
              labelColor: BboColors.primary,
              indicatorColor: BboColors.primary,
              unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
              labelStyle: theme.textTheme.titleMedium?.copyWith(
                letterSpacing: 1.2,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              dividerHeight: 0,
              tabs: [
                Tab(
                  icon: TicketIcon(service: widget.service, index: 0),
                  text: 'Current tickets', // TODO: l10n
                ),
                const Tab(
                  icon: Icon(Icons.inventory_2),
                  text: 'Ticket archive', // TODO: l10n
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildCurrentTickets(context), // list with the ticket card
                const Center(child: Text('Archive')), // TODO: archive content
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTickets(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: Color(0xFFE7ECF3), // light grey behind the cards

      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
        children: [
          Text(
            'Current tickets', // TODO: l10n
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Your currently valid tickets for today's and future journeys.",
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          // TODO: build from real data
          BboTicketCard(service: widget.service, onShowTicket: _openSheet),
        ],
      ),
    );
  }

  Widget _buildScrim() {
    return ListenableBuilder(
      listenable: _slide,
      builder: (context, _) => IgnorePointer(
        ignoring: _slide.isDismissed,
        // Blocks taps on the page, but doesn't close the sheet.
        child: ColoredBox(
          color: Colors.black.withValues(alpha: 0.4 * _slide.value),
        ),
      ),
    );
  }

  Widget _buildSheet(BuildContext context, ScrollController scrollController) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.white,
      elevation: 8,
      child: CustomScrollView(
        controller: scrollController,
        slivers: [
          // Pinned, but still part of the scrollable, so dragging the
          // header also drags the sheet.
          PinnedHeaderSliver(child: _buildSheetHeader(context)),
          SliverList.list(
            children: [
              Padding(
                padding: EdgeInsetsGeometry.symmetric(horizontal: 16),
                child: Row(
                  spacing: 16,
                  children: [
                    // Row gives unbounded width, so the image needs a
                    // width constraint.
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: TicketImage(service: widget.service, index: 2),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text("Ticket", style: TextStyle(fontSize: 12)),
                        const _LiveClock(style: TextStyle(fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: EdgeInsetsGeometry.symmetric(horizontal: 32),
                child: TicketImage(service: widget.service, index: 0),
              ),
              const SizedBox(height: 32),
              TicketImage(service: widget.service, index: 1),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),
              Padding(
                padding: EdgeInsetsGeometry.symmetric(horizontal: 16),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Please remember: ',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      TextSpan(
                        text:
                            'to show your Mobile Ticket during your journey, kindly have ready: \n• this device,\n• with this app, and\n• your photo ID',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: EdgeInsetsGeometry.symmetric(horizontal: 16),
                child: _buildOtherOptions(context),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSheetHeader(BuildContext context) {
    final theme = Theme.of(context);
    final statusBarHeight = MediaQuery.paddingOf(context).top;

    return ListenableBuilder(
      listenable: _sheet,
      builder: (context, _) {
        return ColoredBox(
          color: Colors.white,
          child: Padding(
            // Slides below the status bar as the sheet reaches full screen.
            padding: EdgeInsets.only(top: statusBarHeight * _expansion),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Your Ticket',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: _closeSheet,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildOtherOptions(BuildContext context) {
    final theme = Theme.of(context);
    final rowStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );

    Widget optionRow(String label, Widget icon) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(child: Text(label, style: rowStyle)),
          const SizedBox(width: 14),
          icon,
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        const SizedBox(height: 16),
        Text(
          'Other options', // TODO: l10n
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        optionRow(
          'Other ways to get the ticket', // TODO: l10n
          const Icon(Icons.undo),
        ),
        const Divider(height: 1),
        optionRow(
          'Service & price details', // TODO: l10n
          TicketIcon(
            service: widget.service,
            index: 0,
            size: 32,
            color: Colors.white,
          ),
          // SvgIcon(AppIcons.bboTicket),
        ),
        const Divider(height: 1),
        const SizedBox(height: 32),
        Text(
          'Cancellation not possible', // TODO: l10n
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 16),
        TicketText(
          service: widget.service,
          id: 'bottomDisclaimer',
          style: TextStyle(fontSize: 14),
        ),
      ],
    );
  }
}

/// Current time as HH:mm:ss, updated every second (live ticket clock).
class _LiveClock extends StatefulWidget {
  const _LiveClock({this.style});

  final TextStyle? style;

  @override
  State<_LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<_LiveClock> {
  static final _format = DateFormat('HH:mm:ss');

  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scheduleTick();
  }

  /// Fires right after the next full second, so the display never lags.
  void _scheduleTick() {
    final untilNextSecond = Duration(
      microseconds:
          Duration.microsecondsPerSecond -
          _now.microsecondsSinceEpoch % Duration.microsecondsPerSecond,
    );
    _timer = Timer(untilNextSecond, () {
      setState(() => _now = DateTime.now());
      _scheduleTick();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Text(_format.format(_now), style: widget.style);
}
