import 'dart:async';

import 'package:flutter_helper/grpc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo/l10n/app_localizations.dart';
import 'package:todo/proto/item.pb.dart';
import 'package:todo/services/wear_item_service.dart';
import 'package:todo/wear/wear_app.dart';
import 'package:todo/wear/wear_create_page.dart';

/// The watch's list of item titles (no detail page), triaged or untriaged,
/// switched with a chip and remembered across launches. The untriaged list
/// ends with the items queued on the watch that the phone has not created
/// yet, as that is where they land. When the phone cannot be reached, the
/// last list of the view received is shown with its age.
class WearHomePage extends StatefulWidget {
  const WearHomePage({super.key, required this.service, this.rotaryScroll});

  final WearItemService service;

  /// Crown scroll deltas in logical pixels; none in tests unless given.
  final Stream<double>? rotaryScroll;

  @override
  State<WearHomePage> createState() => _WearHomePageState();
}

class _WearHomePageState extends State<WearHomePage> {
  final ScrollController _scroll = ScrollController();
  StreamSubscription<double>? _rotary;
  late final AppLifecycleListener _lifecycle;

  bool _loading = true;

  /// The view shown; null until the saved one is read.
  ItemView? _view;

  /// Counts loads, so a reply for a view no longer shown is dropped.
  int _loadCount = 0;
  WatchItems? _items;
  Object? _error;
  List<PendingCreate> _pending = const [];

  @override
  void initState() {
    super.initState();
    _rotary = widget.rotaryScroll?.listen(_onRotary);
    // Pending items clear once the phone has created them; reload whenever
    // the watch screen comes back on.
    _lifecycle = AppLifecycleListener(onResume: _load);
    _start();
  }

  Future<void> _start() async {
    final view = await widget.service.loadView();
    if (!mounted) return;
    _view = view;
    await _load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _rotary?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _onRotary(double delta) {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    _scroll.jumpTo(
      (position.pixels + delta).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
  }

  Future<void> _load() async {
    final view = _view;
    if (view == null) return;
    final count = ++_loadCount;
    setState(() => _loading = true);
    // Pending items are read from the watch itself, so they show even when
    // the list cannot be fetched.
    List<PendingCreate> pending;
    try {
      pending = await widget.service.pendingCreates();
    } catch (_) {
      pending = _pending;
    }
    WatchItems? items;
    Object? error;
    try {
      items = await widget.service.listItems(view);
    } catch (e) {
      error = e;
    }
    // A later load (another view, or a refresh) owns the screen now.
    if (!mounted || count != _loadCount) return;
    setState(() {
      _loading = false;
      _pending = pending;
      _items = items;
      _error = error;
    });
  }

  Future<void> _create() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => WearCreatePage(service: widget.service),
      ),
    );
    // New items land untriaged, so show that list.
    if (created == true) await _showView(ItemView.ITEM_VIEW_UNTRIAGED);
  }

  /// Switches to [view], remembers it and loads it from the top.
  Future<void> _showView(ItemView view) async {
    await widget.service.saveView(view);
    if (!mounted) return;
    setState(() {
      _view = view;
      _items = null;
      _error = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    await _load();
  }

  void _toggleView() => _showView(
    _view == ItemView.ITEM_VIEW_UNTRIAGED
        ? ItemView.ITEM_VIEW_TRIAGED
        : ItemView.ITEM_VIEW_UNTRIAGED,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final items = _items;
    final untriaged = _view == ItemView.ITEM_VIEW_UNTRIAGED;
    // Queued items only belong in the untriaged list.
    final pending = untriaged ? _pending : const <PendingCreate>[];
    return Scaffold(
      backgroundColor: Colors.black,
      body: ListView(
        controller: _scroll,
        padding: roundScreenPadding(context),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: l10n.refresh,
                onPressed: _loading ? null : _load,
              ),
              IconButton.filled(
                icon: const Icon(Icons.add),
                tooltip: l10n.addItem,
                onPressed: _create,
              ),
            ],
          ),
          if (_view != null)
            Center(
              child: ActionChip(
                avatar: const Icon(Icons.swap_horiz, size: 16),
                label: Text(untriaged ? l10n.untriaged : l10n.triaged),
                onPressed: _toggleView,
              ),
            ),
          if (_loading && items == null && _error == null)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (items != null && items.fromCache)
            _Banner(
              text:
                  '${items.error!.phoneUnreachable ? l10n.wearPhoneUnreachable : l10n.wearRefreshFailed}'
                  ' · ${l10n.wearUpdatedAt(_formatFetched(items.fetchedAt))}',
            ),
          if (_error != null)
            _Banner(text: _describe(_error!, l10n), isError: true),
          if (items != null && items.items.isEmpty && pending.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                l10n.noItems,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          if (items != null)
            for (final item in items.items) _TitleRow(title: item.title),
          for (final item in pending)
            _TitleRow(title: item.title, pendingLabel: l10n.wearPending),
        ],
      ),
    );
  }

  String _describe(Object error, AppLocalizations l10n) {
    if (error is WearException && error.phoneUnreachable) {
      return l10n.wearPhoneUnreachable;
    }
    return describeError(error);
  }

  /// Time only when fetched today, date and time otherwise.
  String _formatFetched(DateTime fetchedAt) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final sameDay =
        fetchedAt.year == now.year &&
        fetchedAt.month == now.month &&
        fetchedAt.day == now.day;
    return sameDay
        ? DateFormat.Hm(locale).format(fetchedAt)
        : DateFormat.MMMd(locale).add_Hm().format(fetchedAt);
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.title, this.pendingLabel});

  final String title;

  /// Shown under the title of an item not created yet.
  final String? pendingLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pending = pendingLabel != null;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: pending ? FontStyle.italic : null,
              ),
            ),
            if (pending)
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 12,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    pendingLabel!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, this.isError = false});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelSmall?.copyWith(
          color: isError ? theme.colorScheme.error : theme.colorScheme.outline,
        ),
      ),
    );
  }
}
