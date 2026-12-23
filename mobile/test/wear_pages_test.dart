import 'dart:async';

import 'package:flutter_helper/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo/l10n/app_localizations.dart';
import 'package:todo/proto/item.pb.dart';
import 'package:todo/services/wear_item_service.dart';
import 'package:todo/wear/wear_app.dart';
import 'package:todo/wear/wear_create_page.dart';
import 'package:todo/wear/wear_home_page.dart';

/// Scripts the watch service: the lists (or their error), the pending items
/// and the saved view, and records created titles and the views listed. A
/// create adds a pending item, as on a watch.
class _FakeWearItemService extends WearItemService {
  _FakeWearItemService({
    this.items = const [],
    this.untriagedItems,
    List<PendingCreate>? pending,
    this.cachedError,
    this.listError,
    this.view = ItemView.ITEM_VIEW_TRIAGED,
  }) : pending = pending ?? [];

  /// The triaged list, and the untriaged one unless [untriagedItems] is set.
  List<Item> items;

  /// The untriaged list, when it differs from [items].
  List<Item>? untriagedItems;

  /// The saved view: read by [loadView], written by [saveView].
  ItemView view;

  /// The views passed to [listItems], in call order.
  final List<ItemView> viewsListed = [];

  final List<PendingCreate> pending;

  /// When set, [listItems] returns [items] as a cached list with this error.
  WearException? cachedError;

  /// When set, [listItems] throws this.
  Object? listError;

  /// When set, [createItem] throws this.
  Object? createError;

  int listCalls = 0;
  final List<String> created = [];

  static final DateTime fetchedAt = DateTime(2026, 12, 23, 14, 5);

  @override
  Future<WatchItems> listItems(ItemView view) async {
    listCalls++;
    viewsListed.add(view);
    if (listError != null) throw listError!;
    final list = view == ItemView.ITEM_VIEW_UNTRIAGED
        ? (untriagedItems ?? items)
        : items;
    return WatchItems(items: list, fetchedAt: fetchedAt, error: cachedError);
  }

  @override
  Future<ItemView> loadView() async => view;

  @override
  Future<void> saveView(ItemView view) async => this.view = view;

  @override
  Future<void> createItem(String title) async {
    if (createError != null) throw createError!;
    created.add(title.trim());
    pending.add(
      PendingCreate(
        uuid: 'uuid-${created.length}',
        title: title.trim(),
        queuedAt: DateTime(2026, 12, 23),
      ),
    );
  }

  @override
  Future<List<PendingCreate>> pendingCreates() async => List.of(pending);
}

/// Answers the triaged view only when [triaged] completes, and the
/// untriaged view at once.
class _SlowTriagedService extends _FakeWearItemService {
  _SlowTriagedService(this.triaged)
    : super(untriagedItems: [Item(id: 2, title: 'untriaged item')]);

  final Future<WatchItems> triaged;

  @override
  Future<WatchItems> listItems(ItemView view) =>
      view == ItemView.ITEM_VIEW_TRIAGED ? triaged : super.listItems(view);
}

Widget _wrap(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  setUp(setUpInMemoryPrefs);

  // A round watch screen, roughly a Pixel Watch 3 (41 mm) in logical pixels.
  void useWatchScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(384, 384);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  group('WearHomePage', () {
    testWidgets('lists titles, then pending items with a marker', (
      tester,
    ) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService(
        view: ItemView.ITEM_VIEW_UNTRIAGED,
        items: [
          Item(id: 1, title: 'first'),
          Item(id: 2, title: 'second'),
        ],
        pending: [
          PendingCreate(
            uuid: 'u',
            title: 'queued',
            queuedAt: DateTime(2026, 12, 23),
          ),
        ],
      );

      await tester.pumpWidget(_wrap(WearHomePage(service: service)));
      await tester.pumpAndSettle();

      // The last rows sit below the fold of the small round screen.
      Finder text(String t) => find.text(t, skipOffstage: false);
      expect(text('first'), findsOneWidget);
      expect(text('second'), findsOneWidget);
      expect(text('queued'), findsOneWidget);
      expect(text('Pending'), findsOneWidget);
      expect(find.textContaining('Phone unreachable'), findsNothing);
      // Titles come before pending items.
      expect(
        tester.getTopLeft(text('second')).dy,
        lessThan(tester.getTopLeft(text('queued')).dy),
      );
    });

    testWidgets('shows the empty state', (tester) async {
      useWatchScreen(tester);
      await tester.pumpWidget(
        _wrap(WearHomePage(service: _FakeWearItemService())),
      );
      await tester.pumpAndSettle();

      expect(find.text('No items'), findsOneWidget);
    });

    testWidgets('shows a cached list with its age when the phone is away', (
      tester,
    ) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService(
        items: [Item(id: 1, title: 'cached')],
        cachedError: WearException(
          WearErrorCode.phoneUnreachable,
          'no phone is reachable',
        ),
      );

      await tester.pumpWidget(_wrap(WearHomePage(service: service)));
      await tester.pumpAndSettle();

      expect(find.text('cached', skipOffstage: false), findsOneWidget);
      expect(find.textContaining('Phone unreachable'), findsOneWidget);
      expect(find.textContaining('Updated'), findsOneWidget);
    });

    testWidgets('says the refresh failed when the phone answered with an '
        'error', (tester) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService(
        items: [Item(id: 1, title: 'cached')],
        cachedError: WearException('relay_failed', 'server down'),
      );

      await tester.pumpWidget(_wrap(WearHomePage(service: service)));
      await tester.pumpAndSettle();

      expect(find.textContaining('Could not refresh'), findsOneWidget);
    });

    testWidgets('shows an error with no cache, and pending items still', (
      tester,
    ) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService(
        view: ItemView.ITEM_VIEW_UNTRIAGED,
        listError: WearException(WearErrorCode.phoneUnreachable, 'x'),
        pending: [
          PendingCreate(
            uuid: 'u',
            title: 'queued',
            queuedAt: DateTime(2026, 12, 23),
          ),
        ],
      );

      await tester.pumpWidget(_wrap(WearHomePage(service: service)));
      await tester.pumpAndSettle();

      expect(find.text('Phone unreachable'), findsOneWidget);
      expect(find.text('queued'), findsOneWidget);
    });

    testWidgets('shows other errors as their message', (tester) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService(
        listError: WearException('relay_failed', 'server down'),
      );

      await tester.pumpWidget(_wrap(WearHomePage(service: service)));
      await tester.pumpAndSettle();

      expect(find.text('server down'), findsOneWidget);
    });

    testWidgets('refresh reloads the list', (tester) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService(items: [Item(id: 1, title: 'old')]);

      await tester.pumpWidget(_wrap(WearHomePage(service: service)));
      await tester.pumpAndSettle();
      service.items = [Item(id: 2, title: 'new')];
      await tester.tap(find.byTooltip('Refresh'));
      await tester.pumpAndSettle();

      expect(service.listCalls, 2);
      expect(find.text('new'), findsOneWidget);
      expect(find.text('old'), findsNothing);
    });

    testWidgets('the crown scrolls the list', (tester) async {
      useWatchScreen(tester);
      final rotary = StreamController<double>();
      addTearDown(rotary.close);
      final service = _FakeWearItemService(
        items: [for (var i = 1; i <= 30; i++) Item(id: i, title: 'item $i')],
      );

      await tester.pumpWidget(
        _wrap(WearHomePage(service: service, rotaryScroll: rotary.stream)),
      );
      await tester.pumpAndSettle();
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
      expect(scrollable.position.pixels, 0);

      rotary.add(120);
      await tester.pump();
      expect(scrollable.position.pixels, 120);

      // Clamped at the top.
      rotary.add(-1000);
      await tester.pump();
      expect(scrollable.position.pixels, 0);
    });

    testWidgets('opens on the saved view, named on the chip', (tester) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService(
        items: [Item(id: 1, title: 'triaged item')],
        untriagedItems: [Item(id: 2, title: 'untriaged item')],
        view: ItemView.ITEM_VIEW_UNTRIAGED,
      );

      await tester.pumpWidget(_wrap(WearHomePage(service: service)));
      await tester.pumpAndSettle();

      expect(service.viewsListed, [ItemView.ITEM_VIEW_UNTRIAGED]);
      expect(find.widgetWithText(ActionChip, 'Untriaged'), findsOneWidget);
      expect(find.text('untriaged item'), findsOneWidget);
      expect(find.text('triaged item'), findsNothing);
    });

    testWidgets('the chip switches views and remembers the choice', (
      tester,
    ) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService(
        items: [Item(id: 1, title: 'triaged item')],
        untriagedItems: [Item(id: 2, title: 'untriaged item')],
      );

      await tester.pumpWidget(_wrap(WearHomePage(service: service)));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ActionChip, 'Triaged'), findsOneWidget);
      expect(find.text('triaged item'), findsOneWidget);

      await tester.tap(find.byType(ActionChip));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ActionChip, 'Untriaged'), findsOneWidget);
      expect(find.text('untriaged item'), findsOneWidget);
      expect(find.text('triaged item'), findsNothing);
      expect(service.view, ItemView.ITEM_VIEW_UNTRIAGED);

      await tester.tap(find.byType(ActionChip));
      await tester.pumpAndSettle();
      expect(find.text('triaged item'), findsOneWidget);
      expect(service.view, ItemView.ITEM_VIEW_TRIAGED);
      expect(service.viewsListed, [
        ItemView.ITEM_VIEW_TRIAGED,
        ItemView.ITEM_VIEW_UNTRIAGED,
        ItemView.ITEM_VIEW_TRIAGED,
      ]);
    });

    testWidgets('pending items show under Untriaged only', (tester) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService(
        pending: [
          PendingCreate(
            uuid: 'u',
            title: 'queued',
            queuedAt: DateTime(2026, 12, 23),
          ),
        ],
      );

      await tester.pumpWidget(_wrap(WearHomePage(service: service)));
      await tester.pumpAndSettle();
      expect(find.text('queued'), findsNothing);
      // The triaged list is empty, and the queued item does not count.
      expect(find.text('No items'), findsOneWidget);

      await tester.tap(find.byType(ActionChip));
      await tester.pumpAndSettle();
      expect(find.text('queued'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('No items'), findsNothing);
    });

    testWidgets('a reply for a view no longer shown is dropped', (
      tester,
    ) async {
      useWatchScreen(tester);
      final slow = Completer<WatchItems>();
      final service = _SlowTriagedService(slow.future);

      await tester.pumpWidget(_wrap(WearHomePage(service: service)));
      await tester.pump();
      // Switch before the triaged reply arrives.
      await tester.tap(find.byType(ActionChip));
      await tester.pumpAndSettle();
      expect(find.text('untriaged item'), findsOneWidget);

      slow.complete(
        WatchItems(
          items: [Item(id: 1, title: 'late triaged item')],
          fetchedAt: DateTime(2026, 12, 23),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('late triaged item'), findsNothing);
      expect(find.text('untriaged item'), findsOneWidget);
    });

    testWidgets('adding an item queues it and shows it as pending', (
      tester,
    ) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService();

      await tester.pumpWidget(_wrap(WearHomePage(service: service)));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add item'));
      await tester.pumpAndSettle();
      expect(find.byType(WearCreatePage), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'buy milk');
      await tester.pump();
      await tester.tap(find.byTooltip('Save'));
      await tester.pumpAndSettle();

      expect(service.created, ['buy milk']);
      expect(find.byType(WearCreatePage), findsNothing);
      // New items land untriaged, so the watch switches there.
      expect(service.view, ItemView.ITEM_VIEW_UNTRIAGED);
      expect(find.widgetWithText(ActionChip, 'Untriaged'), findsOneWidget);
      expect(find.text('buy milk'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
    });
  });

  group('WearCreatePage', () {
    testWidgets('save is disabled until a title is entered', (tester) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService();
      await tester.pumpWidget(_wrap(WearCreatePage(service: service)));
      await tester.pumpAndSettle();

      IconButton save() => tester.widget<IconButton>(
        find.ancestor(
          of: find.byIcon(Icons.check),
          matching: find.byType(IconButton),
        ),
      );
      expect(save().onPressed, isNull);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      expect(save().onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'title');
      await tester.pump();
      expect(save().onPressed, isNotNull);
    });

    testWidgets('submitting from the keyboard saves', (tester) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService();
      await tester.pumpWidget(_wrap(WearCreatePage(service: service)));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'by voice');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(service.created, ['by voice']);
    });

    testWidgets('shows an error and stays open when queuing fails', (
      tester,
    ) async {
      useWatchScreen(tester);
      final service = _FakeWearItemService()
        ..createError = WearException('queue_failed', 'storage full');
      await tester.pumpWidget(_wrap(WearCreatePage(service: service)));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'x');
      await tester.pump();
      await tester.tap(find.byTooltip('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Failed to create item: storage full'), findsOneWidget);
      expect(find.byType(WearCreatePage), findsOneWidget);
    });
  });

  testWidgets('WearApp shows the home page in a dark theme', (tester) async {
    useWatchScreen(tester);
    await tester.pumpWidget(
      WearApp(
        service: _FakeWearItemService(items: [Item(id: 1, title: 'hello')]),
        rotaryScroll: const Stream.empty(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('hello'), findsOneWidget);
    final context = tester.element(find.byType(WearHomePage));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
