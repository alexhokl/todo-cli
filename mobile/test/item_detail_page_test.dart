import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart';
import 'package:todo/l10n/app_localizations.dart';
import 'package:todo/proto/item.pb.dart';
import 'package:todo/services/item_service.dart';
import 'package:todo/widgets/edit_item_page.dart';
import 'package:todo/widgets/item_detail_page.dart';
import 'package:todo/widgets/select_linked_items_page.dart';

import 'unreachable_backend.dart';

/// Minimal stand-in for [ItemService] that records calls and lets each test
/// script the responses. Extends the real service so the fake never touches
/// the gRPC channel.
class _FakeItemService extends ItemService {
  _FakeItemService({this._item, this.error})
    : comments = const [],
      allLabels = const [],
      allEfforts = const [],
      allItems = const [];

  Item? _item;
  Object? error;

  /// All known labels returned by [listLabels]. Tests may mutate this to
  /// script the add-label picker.
  List<Label> allLabels;

  /// All known efforts returned by [listEfforts]. Tests may mutate this to
  /// script the edit-effort picker.
  List<Effort> allEfforts;

  final List<int> getItemCalls = [];
  final List<int> listCommentsCalls = [];
  final List<int> listLabelsCalls = [];
  final List<({int itemId, String body})> createCommentCalls = [];

  /// Comments returned by [listComments]. The fake also appends newly created
  /// comments here so the page's reload reflects them.
  List<Comment> comments;

  @override
  Future<Item> getItem(int id) async {
    getItemCalls.add(id);
    if (error != null) {
      throw error!;
    }
    return _item ?? Item(id: id, title: 'item $id');
  }

  @override
  Future<List<Label>> listLabels() async {
    listLabelsCalls.add(0);
    if (_listLabelsError != null) {
      throw _listLabelsError!;
    }
    return List<Label>.from(allLabels);
  }

  Object? _listLabelsError;

  final List<({int id, String title, String description})> updateItemCalls = [];
  Object? updateItemError;

  @override
  Future<Item> updateItem({
    required int id,
    required String title,
    required String description,
  }) async {
    updateItemCalls.add((id: id, title: title, description: description));
    if (updateItemError != null) {
      throw updateItemError!;
    }
    // Reflect the change so a reload shows the new title/description.
    if (_item != null) {
      _item = _item!.deepCopy()
        ..title = title
        ..description = description;
    }
    return _item ?? Item(id: id, title: title, description: description);
  }

  @override
  Future<List<Comment>> listComments(int itemId) async {
    listCommentsCalls.add(itemId);
    await listCommentsGate?.future;
    if (_commentsError != null) {
      throw _commentsError!;
    }
    return List<Comment>.from(comments);
  }

  Object? _commentsError;

  /// When set, [listComments] waits for it to complete before answering.
  Completer<void>? listCommentsGate;

  final List<({int id, List<String> add, List<String> remove})>
  updateItemLabelsCalls = [];
  Object? updateItemLabelsError;

  @override
  Future<Item> updateItemLabels({
    required int id,
    List<String>? add,
    List<String>? remove,
  }) async {
    updateItemLabelsCalls.add((
      id: id,
      add: add ?? const [],
      remove: remove ?? const [],
    ));
    if (updateItemLabelsError != null) {
      throw updateItemLabelsError!;
    }
    // Reflect the change in the held item so a reload shows the new state.
    if (_item != null) {
      final updated = _item!.deepCopy();
      if (remove != null) {
        updated.labels.removeWhere((l) => remove.contains(l.name));
      }
      if (add != null) {
        for (final name in add) {
          final match = allLabels.firstWhere(
            (l) => l.name == name,
            orElse: () => Label(id: -1, name: name),
          );
          if (updated.labels.every((l) => l.name != name)) {
            updated.labels.add(match);
          }
        }
      }
      _item = updated;
    }
    return _item ?? Item(id: id);
  }

  final List<({int id, String effort})> setItemEffortCalls = [];
  Object? setItemEffortError;
  Object? _listEffortsError;

  @override
  Future<List<Effort>> listEfforts() async {
    if (_listEffortsError != null) {
      throw _listEffortsError!;
    }
    return List<Effort>.from(allEfforts);
  }

  @override
  Future<Item> setEffort({required int id, required String effort}) async {
    setItemEffortCalls.add((id: id, effort: effort));
    if (setItemEffortError != null) {
      throw setItemEffortError!;
    }
    // Reflect the change so a reload shows the new effort state.
    if (_item != null) {
      final updated = _item!.deepCopy();
      if (effort.isEmpty) {
        updated.clearEffort();
      } else {
        final match = allEfforts.firstWhere(
          (e) => e.name == effort,
          orElse: () => Effort(name: effort),
        );
        updated.effort = match;
      }
      _item = updated;
    }
    return _item ?? Item(id: id);
  }

  final List<({int id, DateTime? dueDate})> updateItemDueDateCalls = [];
  Object? updateItemDueDateError;

  @override
  Future<Item> updateItemDueDate({required int id, DateTime? dueDate}) async {
    updateItemDueDateCalls.add((id: id, dueDate: dueDate));
    if (updateItemDueDateError != null) {
      throw updateItemDueDateError!;
    }
    // Reflect the change so a reload shows the new due-date state.
    if (_item != null) {
      final updated = _item!.deepCopy();
      if (dueDate == null) {
        updated.clearDueDate();
      } else {
        updated.dueDate = Timestamp.fromDateTime(dueDate);
      }
      _item = updated;
    }
    return _item ?? Item(id: id);
  }

  final List<({int id, String url})> updateItemCalendarEventCalls = [];
  Object? updateItemCalendarEventError;

  @override
  Future<Item> updateItemCalendarEvent({
    required int id,
    String url = '',
  }) async {
    updateItemCalendarEventCalls.add((id: id, url: url));
    if (updateItemCalendarEventError != null) {
      throw updateItemCalendarEventError!;
    }
    // Reflect the change so a reload shows the new calendar event state.
    if (_item != null) {
      _item = _item!.deepCopy()..calendarEventUrl = url;
    }
    return _item ?? Item(id: id, calendarEventUrl: url);
  }

  final List<({int id, String url})> updateItemGithubIssueCalls = [];
  Object? updateItemGithubIssueError;

  @override
  Future<Item> updateItemGithubIssue({required int id, String url = ''}) async {
    updateItemGithubIssueCalls.add((id: id, url: url));
    if (updateItemGithubIssueError != null) {
      throw updateItemGithubIssueError!;
    }
    // Reflect the change so a reload shows the new GitHub issue state.
    if (_item != null) {
      _item = _item!.deepCopy()..githubIssueUrl = url;
    }
    return _item ?? Item(id: id, githubIssueUrl: url);
  }

  final List<({int id, List<int> add, List<int> remove})> updateItemLinksCalls =
      [];
  Object? updateItemLinksError;

  /// All known items returned by [listItems]. Tests may mutate this to
  /// script the linked-items selection page.
  List<Item> allItems;

  @override
  Future<ListItemsResult> listItems({
    List<String>? labels,
    ItemView? view,
  }) async {
    return ListItemsResult(
      active: List<Item>.from(allItems),
      completed: const [],
    );
  }

  @override
  Future<Item> updateItemLinks({
    required int id,
    List<int>? add,
    List<int>? remove,
  }) async {
    updateItemLinksCalls.add((
      id: id,
      add: add ?? const [],
      remove: remove ?? const [],
    ));
    if (updateItemLinksError != null) {
      throw updateItemLinksError!;
    }
    // Reflect the change so a reload shows the new linked items.
    if (_item != null) {
      final updated = _item!.deepCopy();
      if (add != null) {
        for (final linkedId in add) {
          final match = allItems.firstWhere(
            (i) => i.id == linkedId,
            orElse: () => Item(id: linkedId, title: 'item $linkedId'),
          );
          if (updated.linkedItems.every((i) => i.id != linkedId)) {
            updated.linkedItems.add(match);
          }
        }
      }
      if (remove != null) {
        updated.linkedItems.removeWhere((i) => remove.contains(i.id));
      }
      _item = updated;
    }
    return _item ?? Item(id: id);
  }

  final List<int> deleteBlockerCalls = [];
  Object? deleteBlockerError;

  final List<({int itemId, String description})> createBlockerCalls = [];
  Object? createBlockerError;

  @override
  Future<void> deleteBlocker({required int id}) async {
    deleteBlockerCalls.add(id);
    if (deleteBlockerError != null) {
      throw deleteBlockerError!;
    }
    // Reflect the change so a reload shows the blocker gone.
    if (_item != null) {
      final updated = _item!.deepCopy()
        ..blockers.removeWhere((b) => b.id == id);
      _item = updated;
    }
  }

  @override
  Future<Blocker> createBlocker({
    required int itemId,
    required String description,
  }) async {
    createBlockerCalls.add((itemId: itemId, description: description));
    if (createBlockerError != null) {
      throw createBlockerError!;
    }
    final nextId =
        (_item?.blockers.fold<int>(0, (m, b) => b.id > m ? b.id : m) ?? 0) + 1;
    final created = Blocker(id: nextId, description: description);
    // Reflect the change so a reload shows the new blocker.
    if (_item != null) {
      _item = _item!.deepCopy()..blockers.add(created);
    }
    return created;
  }

  /// When set, [createComment] waits for it to complete before answering.
  Completer<void>? createCommentGate;

  /// When set, [createComment] throws this instead of adding the comment.
  Object? createCommentError;

  @override
  Future<Comment> createComment({
    required int itemId,
    required String body,
  }) async {
    createCommentCalls.add((itemId: itemId, body: body));
    await createCommentGate?.future;
    if (createCommentError != null) {
      throw createCommentError!;
    }
    final nextId = (comments.fold<int>(0, (m, c) => c.id > m ? c.id : m)) + 1;
    // Use a timestamp strictly greater than any existing comment's so the
    // newest-first sort places the freshly added comment at the top.
    final maxSeconds = comments.fold<Int64>(
      Int64.ZERO,
      (m, c) => c.createdAt.seconds > m ? c.createdAt.seconds : m,
    );
    final created = Comment(
      id: nextId,
      body: body,
      createdAt: Timestamp(seconds: maxSeconds + Int64.ONE),
      author: 'me',
    );
    comments = [...comments, created];
    return created;
  }

  final List<({int id, bool done})> setItemDoneCalls = [];
  Object? setItemDoneError;

  @override
  Future<Item> setItemDone(int id, bool done) async {
    setItemDoneCalls.add((id: id, done: done));
    if (setItemDoneError != null) {
      throw setItemDoneError!;
    }
    // Reflect the change so a reload shows the new done state. The server
    // also clears the priority on both directions, so mirror that here.
    if (_item != null) {
      final updated = _item!.deepCopy()..done = done;
      updated.clearPriority();
      _item = updated;
    }
    return _item ?? Item(id: id, done: done);
  }

  final List<({int id, bool top, bool bottom})> moveItemCalls = [];
  Object? moveItemError;

  final List<int> deleteItemCalls = [];
  Object? deleteItemError;

  @override
  Future<void> deleteItem(int id) async {
    deleteItemCalls.add(id);
    if (deleteItemError != null) {
      throw deleteItemError!;
    }
  }

  @override
  Future<Item> moveItem({
    required int id,
    int? beforeId,
    int? afterId,
    bool top = false,
    bool bottom = false,
    bool changeList = false,
    int? listId,
  }) async {
    moveItemCalls.add((id: id, top: top, bottom: bottom));
    if (moveItemError != null) {
      throw moveItemError!;
    }
    // Reflect the triage so a reload shows the item as triaged (has priority),
    // causing the triage buttons to disappear and the complete/untriage
    // buttons to take their place.
    if (_item != null) {
      _item = _item!.deepCopy()..priority = top ? 10.0 : 1.0;
    }
    return _item ?? Item(id: id, priority: top ? 10.0 : 1.0);
  }

  @override
  Future<void> dispose() async {}
}

Widget _harness({
  required _FakeItemService service,
  required int itemId,
  VoidCallback? onItemChanged,
}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: ItemDetailPage(
        itemId: itemId,
        service: service,
        onItemChanged: onItemChanged,
      ),
    ),
  );
}

void main() {
  // The detail page pins one or two full-width action buttons to the bottom
  // of the screen via Scaffold.bottomNavigationBar. On the default 800x600
  // test surface that bottom bar pushes lower body content (blockers, linked
  // items, comments) below the fold, and ListView lazy-renders only the
  // visible children -- so assertions on those sections would otherwise miss.
  // A tall viewport keeps the whole page materialised without altering the
  // production widget tree. The size is reset after each test.
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(800, 4000);
    addTearDown(view.resetPhysicalSize);
  });

  group('ItemDetailPage', () {
    testWidgets('shows a spinner while loading then the item title and body', (
      tester,
    ) async {
      final service = _FakeItemService(
        item: Item(id: 5, title: 'Ship it', description: 'Cut a release'),
      );
      await tester.pumpWidget(_harness(service: service, itemId: 5));
      // The spinner shows before the first load resolves.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Ship it'), findsWidgets);
      expect(find.text('Cut a release'), findsOneWidget);
      // The item ID is shown in its own section at the top of the body.
      expect(find.text('5'), findsOneWidget);
      expect(service.getItemCalls, [5]);
    });

    testWidgets('reload button refetches the item and its comments', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 5, title: 'Old title'));
      await tester.pumpWidget(_harness(service: service, itemId: 5));
      await tester.pumpAndSettle();
      expect(find.text('Old title'), findsWidgets);

      // Simulate a change made elsewhere (e.g. the CLI).
      service._item = Item(id: 5, title: 'New title');
      await tester.tap(find.byKey(const Key('reload-item-button')));
      await tester.pumpAndSettle();

      expect(service.getItemCalls, [5, 5]);
      expect(service.listCommentsCalls, [5, 5]);
      expect(find.text('New title'), findsWidgets);
      expect(find.text('Old title'), findsNothing);
    });

    testWidgets('shows a muted hint when the description is empty', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'No desc'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(find.text('No description'), findsOneWidget);
    });

    testWidgets('renders labels as chips, effort, blockers, and linked items', (
      tester,
    ) async {
      final item = Item(
        id: 1,
        title: 'Alpha',
        description: 'desc',
        labels: [
          Label(id: 1, name: 'work', colour: '#FF0000'),
          Label(id: 2, name: 'urgent'),
        ],
        effort: Effort(id: 1, name: 'high'),
        blockers: [Blocker(id: 1, description: 'waiting on review')],
        linkedItems: [Item(id: 2, title: 'Beta')],
      );
      final service = _FakeItemService(item: item);
      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // The item ID is shown in its own section at the top of the body.
      expect(find.text('1'), findsOneWidget);
      // Two label InputChips inside the Wrap, each with a close delete icon.
      expect(find.byType(InputChip), findsNWidgets(2));
      expect(find.widgetWithText(InputChip, 'work'), findsOneWidget);
      expect(find.widgetWithText(InputChip, 'urgent'), findsOneWidget);
      // The label chips' delete icons are the close icons inside InputChips.
      expect(
        find.descendant(
          of: find.byType(InputChip),
          matching: find.byIcon(Icons.close),
        ),
        findsNWidgets(2),
      );
      // The blocker row carries its own remove button.
      expect(find.byKey(const ValueKey('remove-blocker-1')), findsOneWidget);
      expect(find.text('high'), findsOneWidget);
      expect(find.text('waiting on review'), findsOneWidget);
      // The linked-items section is below the fold, so scroll it into view
      // before asserting on the remove-link button and the linked title.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('remove-link-2')),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('remove-link-2')), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
    });

    testWidgets('shows muted hints when optional collections are empty', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Bare'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(find.text('No effort'), findsOneWidget);
      expect(find.text('No labels'), findsOneWidget);
      expect(find.text('No blockers'), findsOneWidget);
      expect(find.text('No linked items'), findsOneWidget);
    });

    testWidgets('shows the due date when present', (tester) async {
      final item = Item(
        id: 1,
        title: 'Scheduled',
        dueDate: Timestamp(seconds: Int64(0)),
        priority: 42,
      );
      final service = _FakeItemService(item: item);
      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // Epoch is rendered as a localised date string starting with 1970.
      expect(find.textContaining('1970'), findsOneWidget);
      // Priority is no longer rendered on the details page.
      expect(find.text('42'), findsNothing);
    });

    testWidgets('shows the triaged status icon next to the title', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          service: _FakeItemService(
            item: Item(id: 1, title: 'Triaged', priority: 1.0),
          ),
          itemId: 1,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.low_priority), findsOneWidget);
    });

    testWidgets('shows the untriaged status icon next to the title', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          service: _FakeItemService(item: Item(id: 2, title: 'Untriaged')),
          itemId: 2,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);
    });

    testWidgets('shows the done status icon next to the title', (tester) async {
      await tester.pumpWidget(
        _harness(
          service: _FakeItemService(
            item: Item(id: 3, title: 'Done', done: true),
          ),
          itemId: 3,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('shows noComments hint when there are no comments', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Quiet'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(find.text('No comments'), findsOneWidget);
    });

    testWidgets('renders comments in descending create-date order', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Talk'))
        ..comments = [
          Comment(
            id: 1,
            body: 'oldest',
            createdAt: Timestamp(seconds: Int64(100)),
            author: 'a',
          ),
          Comment(
            id: 2,
            body: 'newest',
            createdAt: Timestamp(seconds: Int64(300)),
            author: 'b',
          ),
          Comment(
            id: 3,
            body: 'middle',
            createdAt: Timestamp(seconds: Int64(200)),
            author: 'c',
          ),
        ];

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // The comments section shows all three bodies.
      expect(find.text('oldest'), findsOneWidget);
      expect(find.text('middle'), findsOneWidget);
      expect(find.text('newest'), findsOneWidget);

      // Newest appears above middle, which appears above oldest. Use the
      // vertical position of the Card widgets to assert the order.
      final newestRect = tester.getRect(find.widgetWithText(Card, 'newest'));
      final middleRect = tester.getRect(find.widgetWithText(Card, 'middle'));
      final oldestRect = tester.getRect(find.widgetWithText(Card, 'oldest'));
      expect(newestRect.top, lessThan(middleRect.top));
      expect(middleRect.top, lessThan(oldestRect.top));
    });

    testWidgets('typing and sending adds a comment at the top', (tester) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Talk'))
        ..comments = [
          Comment(
            id: 1,
            body: 'old',
            createdAt: Timestamp(seconds: Int64(100)),
            author: 'a',
          ),
        ];

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // The comments section is at the bottom of the page, so scroll it
      // into view before interacting.
      await tester.scrollUntilVisible(
        find.byKey(const Key('add-comment-field')),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('add-comment-field')),
        'fresh',
      );
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('add-comment-field')),
          matching: find.byIcon(Icons.send),
        ),
      );
      await tester.pumpAndSettle();

      // createComment was called with the typed body.
      expect(service.createCommentCalls, [(itemId: 1, body: 'fresh')]);
      // The text field was cleared.
      final field = tester.widget<TextField>(
        find.byKey(const Key('add-comment-field')),
      );
      expect(field.controller!.text, isEmpty);
      // The new comment appears at the top (its card is above the old one).
      expect(find.text('fresh'), findsOneWidget);
      final freshRect = tester.getRect(find.widgetWithText(Card, 'fresh'));
      final oldRect = tester.getRect(find.widgetWithText(Card, 'old'));
      expect(freshRect.top, lessThan(oldRect.top));
      // listComments was called twice: initial load + reload after add.
      expect(service.listCommentsCalls, [1, 1]);
    });

    testWidgets('submitting an empty body shows an error and does not add', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Talk'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // Submit with an empty field. The comments section may be off-screen
      // because the page content is taller than the viewport, so scroll it
      // into view first, then tap the send icon to trigger validation.
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('add-comment-field')), '');
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('add-comment-field')),
          matching: find.byIcon(Icons.send),
        ),
      );
      await tester.pump();

      // The validation error is shown (the field's errorText, not the hint).
      final field = tester.widget<TextField>(
        find.byKey(const Key('add-comment-field')),
      );
      expect(field.decoration!.errorText, 'Enter a comment');
      expect(service.createCommentCalls, isEmpty);
    });

    testWidgets('listComments failure shows an inline error and retry', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Talk'))
        .._commentsError = ItemException('comments down');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // The page itself rendered (item title is visible).
      expect(find.text('Talk'), findsWidgets);
      // The inline comments error is shown.
      expect(find.text('comments down'), findsOneWidget);

      // Recover and retry. The comments retry button may be off-screen
      // because the page content is taller than the viewport (the Edit-effort
      // button added height to the page), so drag the ListView to bring it
      // into view, then tap the enclosing FilledButton (tapping the icon
      // directly does not always propagate when partially obscured).
      service._commentsError = null;
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(
        find.ancestor(
          of: find.byIcon(Icons.refresh),
          matching: find.byType(FilledButton),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('comments down'), findsNothing);
      expect(find.text('No comments'), findsOneWidget);
      expect(service.listCommentsCalls, [1, 1]);
    });

    testWidgets('error state shows the message and Retry re-fetches', (
      tester,
    ) async {
      final service = _FakeItemService(error: ItemException('boom'));

      await tester.pumpWidget(_harness(service: service, itemId: 9));
      await tester.pumpAndSettle();

      expect(find.text('boom'), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);

      // Recover: the next getItem call succeeds.
      service.error = null;
      service._item = Item(id: 9, title: 'Recovered');

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(find.text('boom'), findsNothing);
      expect(find.text('Recovered'), findsWidgets);
      expect(service.getItemCalls, [9, 9]);
    });
  });

  group('ItemDetailPage markdown rendering', () {
    testWidgets('renders the description as GitHub-Flavored Markdown', (
      tester,
    ) async {
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Doc', description: '## Heading\n\n**bold**'),
      );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // The description is rendered through a GptMarkdown widget, not a
      // plain Text. The bold text and heading both appear as rendered text.
      expect(find.byType(GptMarkdown), findsWidgets);
      expect(find.text('bold'), findsOneWidget);
      expect(find.text('Heading'), findsOneWidget);
    });

    testWidgets('renders each comment body as GitHub-Flavored Markdown', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Talk'))
        ..comments = [
          Comment(
            id: 1,
            body: '- item one\n- item two',
            createdAt: Timestamp(seconds: Int64(100)),
            author: 'a',
          ),
        ];

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // Both list items render as text inside a GptMarkdown within the
      // comment card.
      expect(find.byType(GptMarkdown), findsWidgets);
      expect(find.text('item one'), findsOneWidget);
      expect(find.text('item two'), findsOneWidget);
    });

    testWidgets('shows a copy-to-clipboard button on each markdown block', (
      tester,
    ) async {
      final service =
          _FakeItemService(
              item: Item(id: 1, title: 'Doc', description: 'desc'),
            )
            ..comments = [
              Comment(
                id: 1,
                body: 'remark',
                createdAt: Timestamp(seconds: Int64(100)),
                author: 'a',
              ),
            ];

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // The description's copy button is at the top of the page. With the
      // tall test viewport the whole page (including the comment) is
      // materialised, so both copy buttons are present up front.
      expect(find.byIcon(Icons.copy), findsNWidgets(2));

      // Tapping the description's copy button shows the confirmation SnackBar.
      await tester.tap(find.byIcon(Icons.copy).first);
      await tester.pump();
      expect(find.text('Copied to clipboard'), findsOneWidget);

      // The comment's body is rendered with its own copy button.
      expect(find.text('remark'), findsOneWidget);
      expect(find.byIcon(Icons.copy), findsNWidgets(2));
    });

    testWidgets('tapping a markdown link does not crash the page', (
      tester,
    ) async {
      // url_launcher has no platform backing in widget tests, so launching
      // either no-ops or surfaces a failure SnackBar; the page must remain
      // intact in either case.
      final service = _FakeItemService(
        item: Item(
          id: 1,
          title: 'Link',
          description: '[Flutter](https://flutter.dev)',
        ),
      );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // Tap the rendered link text. In GptMarkdown the link is a RichText
      // widget; find it by the link's display text. The tap should not throw.
      expect(find.text('Flutter', findRichText: true), findsOneWidget);
      await tester.tap(find.text('Flutter', findRichText: true));
      await tester.pumpAndSettle();

      // The page is still intact: the app bar title is visible.
      expect(find.text('Link'), findsWidgets);
    });
  });

  group('ItemDetailPage label removal', () {
    testWidgets('tapping the chip delete icon optimistically removes the label', (
      tester,
    ) async {
      final item = Item(
        id: 1,
        title: 'Tagged',
        labels: [
          Label(id: 1, name: 'work', colour: '#FF0000'),
          Label(id: 2, name: 'urgent'),
        ],
      );
      final service = _FakeItemService(item: item);
      var changedCalls = 0;

      await tester.pumpWidget(
        _harness(
          service: service,
          itemId: 1,
          onItemChanged: () => changedCalls++,
        ),
      );
      await tester.pumpAndSettle();

      // Both labels are present initially.
      expect(find.widgetWithText(InputChip, 'work'), findsOneWidget);
      expect(find.widgetWithText(InputChip, 'urgent'), findsOneWidget);

      // Tap the delete icon on the 'work' chip.
      final workChip = find.widgetWithText(InputChip, 'work');
      await tester.tap(
        find.descendant(of: workChip, matching: find.byIcon(Icons.close)),
      );
      await tester.pumpAndSettle();

      // The 'work' chip disappeared immediately (optimistic), 'urgent' remains.
      expect(find.widgetWithText(InputChip, 'work'), findsNothing);
      expect(find.widgetWithText(InputChip, 'urgent'), findsOneWidget);
      // updateItemLabels was called to detach 'work' by name.
      expect(service.updateItemLabelsCalls, hasLength(1));
      expect(service.updateItemLabelsCalls.single.id, 1);
      expect(service.updateItemLabelsCalls.single.add, isEmpty);
      expect(service.updateItemLabelsCalls.single.remove, ['work']);
      // No failure SnackBar was shown.
      expect(find.byType(SnackBar), findsNothing);
      // The parent-list refresh callback fires exactly once after success.
      expect(changedCalls, 1);
    });

    testWidgets('a failed removal shows a SnackBar and reverts the chip', (
      tester,
    ) async {
      final item = Item(
        id: 1,
        title: 'Tagged',
        labels: [Label(id: 1, name: 'work', colour: '#FF0000')],
      );
      final service = _FakeItemService(item: item)
        ..updateItemLabelsError = ItemException('server says no');
      var changedCalls = 0;

      await tester.pumpWidget(
        _harness(
          service: service,
          itemId: 1,
          onItemChanged: () => changedCalls++,
        ),
      );
      await tester.pumpAndSettle();

      final chip = find.widgetWithText(InputChip, 'work');
      await tester.tap(
        find.descendant(of: chip, matching: find.byIcon(Icons.close)),
      );
      await tester.pumpAndSettle();

      // The failure SnackBar is shown with the localised message.
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Failed to remove label'), findsOneWidget);
      // The chip reappeared after the reload reverted the optimistic removal.
      expect(find.widgetWithText(InputChip, 'work'), findsOneWidget);
      // updateItemLabels was attempted.
      expect(service.updateItemLabelsCalls, hasLength(1));
      // getItem was called again to revert (initial load + reload on failure).
      expect(service.getItemCalls, [1, 1]);
      // The call was attempted but failed; the list-refresh callback must
      // not fire (no change to refresh).
      expect(changedCalls, 0);
    });
  });

  group('ItemDetailPage add label', () {
    testWidgets('shows an Add label button in the labels section', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Tagged'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      final button = find.byTooltip('Add label');
      expect(button, findsOneWidget);
    });

    testWidgets('tapping the button opens a dialog of unattached labels', (
      tester,
    ) async {
      final service =
          _FakeItemService(
              item: Item(
                id: 1,
                title: 'Tagged',
                labels: [Label(id: 1, name: 'work', colour: '#FF0000')],
              ),
            )
            ..allLabels = [
              Label(id: 1, name: 'work', colour: '#FF0000'),
              Label(id: 2, name: 'urgent'),
              Label(id: 3, name: 'docs'),
            ];

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Add label'));
      await tester.pumpAndSettle();

      // The dialog lists the two unattached labels; the attached one is
      // absent from the dialog's options (it's still shown as a chip on the
      // page behind the dialog).
      final dialog = find.byType(SimpleDialog);
      expect(dialog, findsOneWidget);
      expect(
        find.descendant(of: dialog, matching: find.text('urgent')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('docs')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('work')),
        findsNothing,
      );
    });

    testWidgets('selecting a label attaches it and shows a confirmation', (
      tester,
    ) async {
      final service =
          _FakeItemService(
              item: Item(
                id: 1,
                title: 'Tagged',
                labels: [Label(id: 1, name: 'work', colour: '#FF0000')],
              ),
            )
            ..allLabels = [
              Label(id: 1, name: 'work', colour: '#FF0000'),
              Label(id: 2, name: 'urgent'),
            ];
      var changedCalls = 0;

      await tester.pumpWidget(
        _harness(
          service: service,
          itemId: 1,
          onItemChanged: () => changedCalls++,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Add label'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('urgent'));
      await tester.pumpAndSettle();

      // updateItemLabels was called to attach 'urgent' by name.
      expect(service.updateItemLabelsCalls, hasLength(1));
      expect(service.updateItemLabelsCalls.single.id, 1);
      expect(service.updateItemLabelsCalls.single.add, ['urgent']);
      expect(service.updateItemLabelsCalls.single.remove, isEmpty);
      // The confirmation SnackBar is shown.
      expect(find.text('Label added'), findsOneWidget);
      // The new chip appears after the optimistic add + reload.
      expect(find.widgetWithText(InputChip, 'urgent'), findsOneWidget);
      // The parent-list refresh callback fires exactly once after success.
      expect(changedCalls, 1);
    });

    testWidgets('a failed add shows a SnackBar and reverts the chip', (
      tester,
    ) async {
      final service =
          _FakeItemService(
              item: Item(
                id: 1,
                title: 'Tagged',
                labels: [Label(id: 1, name: 'work', colour: '#FF0000')],
              ),
            )
            ..allLabels = [
              Label(id: 1, name: 'work', colour: '#FF0000'),
              Label(id: 2, name: 'urgent'),
            ]
            ..updateItemLabelsError = ItemException('server says no');
      var changedCalls = 0;

      await tester.pumpWidget(
        _harness(
          service: service,
          itemId: 1,
          onItemChanged: () => changedCalls++,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Add label'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('urgent'));
      await tester.pumpAndSettle();

      // The failure SnackBar is shown.
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Failed to add label'), findsOneWidget);
      // The optimistic 'urgent' chip was reverted by the reload.
      expect(find.widgetWithText(InputChip, 'urgent'), findsNothing);
      expect(service.updateItemLabelsCalls, hasLength(1));
      // getItem re-fetched to revert: initial load + reload on failure.
      expect(service.getItemCalls, [1, 1]);
      // The call was attempted but failed; the list-refresh callback must
      // not fire (no change to refresh).
      expect(changedCalls, 0);
    });

    testWidgets('shows noMoreLabels when all known labels are attached', (
      tester,
    ) async {
      final service = _FakeItemService(
        item: Item(
          id: 1,
          title: 'Tagged',
          labels: [Label(id: 1, name: 'work', colour: '#FF0000')],
        ),
      )..allLabels = [Label(id: 1, name: 'work', colour: '#FF0000')];

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Add label'));
      await tester.pumpAndSettle();

      // The dialog shows the no-more-labels message and no options.
      expect(find.byType(SimpleDialog), findsOneWidget);
      expect(find.text('No more labels to add'), findsOneWidget);
    });
  });

  group('ItemDetailPage effort', () {
    testWidgets('renders an Edit effort button next to the effort section', (
      tester,
    ) async {
      final service = _FakeItemService(
        item: Item(
          id: 1,
          title: 'Alpha',
          effort: Effort(id: 1, name: 'high'),
        ),
      )..allEfforts = [Effort(id: 1, name: 'high'), Effort(id: 2, name: 'low')];

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // The current effort name is rendered.
      expect(find.text('high'), findsOneWidget);
      // The Edit effort button is present.
      expect(find.byTooltip('Edit effort'), findsOneWidget);
    });

    testWidgets(
      'tapping the button opens a dialog listing all efforts plus No effort',
      (tester) async {
        final service =
            _FakeItemService(
                item: Item(
                  id: 1,
                  title: 'Alpha',
                  effort: Effort(id: 1, name: 'high'),
                ),
              )
              ..allEfforts = [
                Effort(id: 1, name: 'high'),
                Effort(id: 2, name: 'low'),
              ];

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Edit effort'));
        await tester.pumpAndSettle();

        // The dialog lists every effort (including the currently-set one) plus
        // the leading "No effort" option.
        final dialog = find.byType(SimpleDialog);
        expect(dialog, findsOneWidget);
        expect(
          find.descendant(of: dialog, matching: find.text('No effort')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: dialog, matching: find.text('high')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: dialog, matching: find.text('low')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'selecting an effort calls setEffort, shows a SnackBar, and updates the section',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'))
          ..allEfforts = [
            Effort(id: 1, name: 'high'),
            Effort(id: 2, name: 'low'),
          ];

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        // Initially no effort is set.
        expect(find.text('No effort'), findsOneWidget);

        await tester.tap(find.byTooltip('Edit effort'));
        await tester.pumpAndSettle();

        // Tap the "low" option in the dialog.
        await tester.tap(find.text('low'));
        await tester.pumpAndSettle();

        // setEffort was called with the effort name.
        expect(service.setItemEffortCalls, hasLength(1));
        expect(service.setItemEffortCalls.single.id, 1);
        expect(service.setItemEffortCalls.single.effort, 'low');
        // The confirmation SnackBar is shown.
        expect(find.text('Effort updated'), findsOneWidget);
        // The section now shows the new effort name.
        expect(find.text('low'), findsOneWidget);
      },
    );

    testWidgets('selecting No effort clears the effort', (tester) async {
      final service = _FakeItemService(
        item: Item(
          id: 1,
          title: 'Alpha',
          effort: Effort(id: 1, name: 'high'),
        ),
      )..allEfforts = [Effort(id: 1, name: 'high')];

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // The effort name is shown initially.
      expect(find.text('high'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit effort'));
      await tester.pumpAndSettle();

      // Tap the "No effort" option (first in the dialog). There are two
      // widgets with the text "No effort" (the muted hint on the page behind
      // the dialog and the dialog option); target the one inside the dialog.
      final dialog = find.byType(SimpleDialog);
      await tester.tap(
        find.descendant(of: dialog, matching: find.text('No effort')),
      );
      await tester.pumpAndSettle();

      // setEffort was called with an empty string to clear.
      expect(service.setItemEffortCalls, hasLength(1));
      expect(service.setItemEffortCalls.single.effort, isEmpty);
      // The section now shows the muted "No effort" hint.
      expect(find.text('Effort updated'), findsOneWidget);
    });

    testWidgets('a failed set shows a SnackBar and reverts the effort', (
      tester,
    ) async {
      final service =
          _FakeItemService(
              item: Item(
                id: 1,
                title: 'Alpha',
                effort: Effort(id: 1, name: 'high'),
              ),
            )
            ..allEfforts = [
              Effort(id: 1, name: 'high'),
              Effort(id: 2, name: 'low'),
            ]
            ..setItemEffortError = ItemException('server says no');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit effort'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('low'));
      await tester.pumpAndSettle();

      // The failure SnackBar is shown.
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Failed to set effort'), findsOneWidget);
      // The optimistic change was reverted by the reload: the section shows
      // the original effort name again.
      expect(find.text('high'), findsOneWidget);
      expect(service.setItemEffortCalls, hasLength(1));
      // getItem re-fetched to revert: initial load + reload on failure.
      expect(service.getItemCalls, [1, 1]);
    });

    testWidgets(
      'a failed effort-catalogue load surfaces a SnackBar when tapped',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'))
          .._listEffortsError = ItemException('efforts unavailable');

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Edit effort'));
        await tester.pumpAndSettle();

        // The failure is surfaced as a SnackBar rather than opening the dialog.
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.textContaining('Failed to set effort'), findsOneWidget);
        expect(find.byType(SimpleDialog), findsNothing);
      },
    );
  });

  group('ItemDetailPage due date', () {
    testWidgets('shows the no-due-date hint when the item has no due date', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // The muted hint is shown and the edit button is present.
      expect(find.text('No due date'), findsOneWidget);
      expect(find.byTooltip('Edit due date'), findsOneWidget);
      // The clear button is not shown when there is no due date.
      expect(find.byTooltip('Clear due date'), findsNothing);
    });

    testWidgets(
      'selecting a date calls updateItemDueDate and updates the section',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'));

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        expect(find.text('No due date'), findsOneWidget);

        await tester.tap(find.byTooltip('Edit due date'));
        await tester.pumpAndSettle();

        // A date picker dialog is open. Confirm the default selection to set
        // the due date to today.
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        // updateItemDueDate was called once with today's date (00:00 local).
        expect(service.updateItemDueDateCalls, hasLength(1));
        expect(service.updateItemDueDateCalls.single.id, 1);
        final now = DateTime.now();
        final dueDate = service.updateItemDueDateCalls.single.dueDate!;
        expect(dueDate.year, now.year);
        expect(dueDate.month, now.month);
        expect(dueDate.day, now.day);
        expect(dueDate.hour, 0);
        expect(dueDate.minute, 0);

        // The confirmation SnackBar is shown.
        expect(find.text('Due date updated'), findsOneWidget);
        // The section now shows the formatted date instead of the hint.
        expect(find.text('No due date'), findsNothing);
        final expected =
            '${now.year}-${now.month.toString().padLeft(2, '0')}'
            '-${now.day.toString().padLeft(2, '0')}';
        expect(find.text(expected), findsOneWidget);
        // The clear button is now shown.
        expect(find.byTooltip('Clear due date'), findsOneWidget);
      },
    );

    testWidgets('tapping the clear button calls updateItemDueDate with null', (
      tester,
    ) async {
      final existing = DateTime(2024, 3, 15);
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Alpha')
          ..dueDate = Timestamp.fromDateTime(existing),
      );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // The formatted date is shown initially.
      expect(find.text('2024-03-15'), findsOneWidget);
      expect(find.byTooltip('Clear due date'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear due date'));
      await tester.pumpAndSettle();

      // updateItemDueDate was called with a null due date to clear it.
      expect(service.updateItemDueDateCalls, hasLength(1));
      expect(service.updateItemDueDateCalls.single.id, 1);
      expect(service.updateItemDueDateCalls.single.dueDate, isNull);

      // The confirmation SnackBar is shown.
      expect(find.text('Due date cleared'), findsOneWidget);
      // The section now shows the muted hint again.
      expect(find.text('No due date'), findsOneWidget);
      expect(find.text('2024-03-15'), findsNothing);
      expect(find.byTooltip('Clear due date'), findsNothing);
    });

    testWidgets(
      'a failed update shows an error SnackBar and reverts the change',
      (tester) async {
        final existing = DateTime(2024, 3, 15);
        final service = _FakeItemService(
          item: Item(id: 1, title: 'Alpha')
            ..dueDate = Timestamp.fromDateTime(existing),
        )..updateItemDueDateError = ItemException('server says no');

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        expect(find.text('2024-03-15'), findsOneWidget);

        await tester.tap(find.byTooltip('Clear due date'));
        await tester.pumpAndSettle();

        // The failure SnackBar is shown.
        expect(find.byType(SnackBar), findsOneWidget);
        expect(
          find.textContaining('Failed to update due date'),
          findsOneWidget,
        );
        // The optimistic change was reverted by the reload: the original date is
        // shown again.
        expect(find.text('2024-03-15'), findsOneWidget);
        expect(service.updateItemDueDateCalls, hasLength(1));
        // getItem re-fetched to revert: initial load + reload on failure.
        expect(service.getItemCalls, [1, 1]);
      },
    );

    testWidgets('dismissing the date picker makes no request', (tester) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit due date'));
      await tester.pumpAndSettle();

      // Cancel the dialog.
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // No request was made and the hint is still shown.
      expect(service.updateItemDueDateCalls, isEmpty);
      expect(find.text('No due date'), findsOneWidget);
    });
  });

  group('ItemDetailPage calendar event', () {
    const eventUrl = 'https://calendar.google.com/calendar/event?eid=abc';

    testWidgets('shows the no-calendar-event hint when the item has no link', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(find.text('No calendar event'), findsOneWidget);
      expect(find.byTooltip('Edit calendar event'), findsOneWidget);
      expect(find.byTooltip('Clear calendar event'), findsNothing);
    });

    testWidgets('shows the link when the item has one', (tester) async {
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Alpha', calendarEventUrl: eventUrl),
      );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('calendar-event-link')), findsOneWidget);
      expect(find.text(eventUrl), findsOneWidget);
      expect(find.text('No calendar event'), findsNothing);
      expect(find.byTooltip('Clear calendar event'), findsOneWidget);
    });

    testWidgets('saving the dialog calls updateItemCalendarEvent', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit calendar event'));
      await tester.pumpAndSettle();

      // Surrounding whitespace from a paste is trimmed before saving.
      await tester.enterText(
        find.byKey(const Key('calendar-event-field')),
        '  $eventUrl  ',
      );
      await tester.tap(find.byKey(const Key('save-calendar-event')));
      await tester.pumpAndSettle();

      expect(service.updateItemCalendarEventCalls, hasLength(1));
      expect(service.updateItemCalendarEventCalls.single.id, 1);
      expect(service.updateItemCalendarEventCalls.single.url, eventUrl);
      expect(find.text('Calendar event updated'), findsOneWidget);
      expect(find.text(eventUrl), findsOneWidget);
      expect(find.byTooltip('Clear calendar event'), findsOneWidget);
    });

    testWidgets('cancelling the dialog makes no call', (tester) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit calendar event'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('calendar-event-field')),
        eventUrl,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(service.updateItemCalendarEventCalls, isEmpty);
      expect(find.text('No calendar event'), findsOneWidget);
    });

    testWidgets('a rejected link shows an error SnackBar and keeps the hint', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'))
        ..updateItemCalendarEventError = ItemException(
          'calendar event url must be a Google Calendar https link',
        );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit calendar event'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('calendar-event-field')),
        'https://example.com',
      );
      await tester.tap(find.byKey(const Key('save-calendar-event')));
      await tester.pumpAndSettle();

      expect(service.updateItemCalendarEventCalls, hasLength(1));
      expect(
        find.textContaining('Failed to update calendar event'),
        findsOneWidget,
      );
      expect(find.text('No calendar event'), findsOneWidget);
      expect(find.text('https://example.com'), findsNothing);
    });

    testWidgets(
      'tapping the clear button calls updateItemCalendarEvent with an '
      'empty url',
      (tester) async {
        final service = _FakeItemService(
          item: Item(id: 1, title: 'Alpha', calendarEventUrl: eventUrl),
        );

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Clear calendar event'));
        await tester.pumpAndSettle();

        expect(service.updateItemCalendarEventCalls, hasLength(1));
        expect(service.updateItemCalendarEventCalls.single.url, isEmpty);
        expect(find.text('Calendar event cleared'), findsOneWidget);
        expect(find.text('No calendar event'), findsOneWidget);
        expect(find.text(eventUrl), findsNothing);
      },
    );

    testWidgets(
      'a failed clear shows an error SnackBar and reverts the change',
      (tester) async {
        final service = _FakeItemService(
          item: Item(id: 1, title: 'Alpha', calendarEventUrl: eventUrl),
        )..updateItemCalendarEventError = ItemException('server says no');

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Clear calendar event'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Failed to update calendar event'),
          findsOneWidget,
        );
        expect(find.text(eventUrl), findsOneWidget);
        expect(service.getItemCalls, [1, 1]);
      },
    );
  });

  group('ItemDetailPage GitHub issue', () {
    const issueUrl = 'https://github.com/alexhokl/todo-cli/issues/12';

    testWidgets('shows the no-github-issue hint when the item has no link', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(find.text('No GitHub issue'), findsOneWidget);
      expect(find.byTooltip('Edit GitHub issue'), findsOneWidget);
      expect(find.byTooltip('Clear GitHub issue'), findsNothing);
    });

    testWidgets('shows the link when the item has one', (tester) async {
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Alpha', githubIssueUrl: issueUrl),
      );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('github-issue-link')), findsOneWidget);
      expect(find.text(issueUrl), findsOneWidget);
      expect(find.text('No GitHub issue'), findsNothing);
      expect(find.byTooltip('Clear GitHub issue'), findsOneWidget);
    });

    testWidgets('saving the dialog calls updateItemGithubIssue', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit GitHub issue'));
      await tester.pumpAndSettle();

      // Surrounding whitespace from a paste is trimmed before saving.
      await tester.enterText(
        find.byKey(const Key('github-issue-field')),
        '  $issueUrl  ',
      );
      await tester.tap(find.byKey(const Key('save-github-issue')));
      await tester.pumpAndSettle();

      expect(service.updateItemGithubIssueCalls, hasLength(1));
      expect(service.updateItemGithubIssueCalls.single.id, 1);
      expect(service.updateItemGithubIssueCalls.single.url, issueUrl);
      expect(find.text('GitHub issue updated'), findsOneWidget);
      expect(find.text(issueUrl), findsOneWidget);
      expect(find.byTooltip('Clear GitHub issue'), findsOneWidget);
    });

    testWidgets('cancelling the dialog makes no call', (tester) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit GitHub issue'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('github-issue-field')),
        issueUrl,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(service.updateItemGithubIssueCalls, isEmpty);
      expect(find.text('No GitHub issue'), findsOneWidget);
    });

    testWidgets('a rejected link shows an error SnackBar and keeps the hint', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'))
        ..updateItemGithubIssueError = ItemException(
          'github issue url must be an https link of the form https://github.com/<owner>/<repo>/issues/<number>',
        );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit GitHub issue'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('github-issue-field')),
        'https://github.com/alexhokl/todo-cli/pull/12',
      );
      await tester.tap(find.byKey(const Key('save-github-issue')));
      await tester.pumpAndSettle();

      expect(service.updateItemGithubIssueCalls, hasLength(1));
      expect(
        find.textContaining('Failed to update GitHub issue'),
        findsOneWidget,
      );
      expect(find.text('No GitHub issue'), findsOneWidget);
      expect(
        find.text('https://github.com/alexhokl/todo-cli/pull/12'),
        findsNothing,
      );
    });

    testWidgets('tapping the clear button calls updateItemGithubIssue with an '
        'empty url', (tester) async {
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Alpha', githubIssueUrl: issueUrl),
      );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Clear GitHub issue'));
      await tester.pumpAndSettle();

      expect(service.updateItemGithubIssueCalls, hasLength(1));
      expect(service.updateItemGithubIssueCalls.single.url, isEmpty);
      expect(find.text('GitHub issue cleared'), findsOneWidget);
      expect(find.text('No GitHub issue'), findsOneWidget);
      expect(find.text(issueUrl), findsNothing);
    });

    testWidgets(
      'a failed clear shows an error SnackBar and reverts the change',
      (tester) async {
        final service = _FakeItemService(
          item: Item(id: 1, title: 'Alpha', githubIssueUrl: issueUrl),
        )..updateItemGithubIssueError = ItemException('server says no');

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Clear GitHub issue'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Failed to update GitHub issue'),
          findsOneWidget,
        );
        expect(find.text(issueUrl), findsOneWidget);
        expect(service.getItemCalls, [1, 1]);
      },
    );
  });

  group('ItemDetailPage linked items', () {
    testWidgets(
      'renders an Add linked items button below the linked items section',
      (tester) async {
        final service = _FakeItemService(
          item: Item(
            id: 1,
            title: 'Alpha',
            linkedItems: [Item(id: 2, title: 'Beta')],
          ),
        );

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        // The linked item is rendered and the Add linked items button is present.
        expect(find.text('Beta'), findsOneWidget);
        expect(find.byTooltip('Add linked items'), findsOneWidget);
      },
    );

    testWidgets('tapping the button pushes SelectLinkedItemsPage', (
      tester,
    ) async {
      final service = _FakeItemService(
        item: Item(
          id: 1,
          title: 'Alpha',
          linkedItems: [Item(id: 2, title: 'Beta')],
        ),
      )..allItems = [Item(id: 2, title: 'Beta'), Item(id: 3, title: 'Gamma')];

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Add linked items'));
      await tester.pumpAndSettle();

      // The selection page is on stage. The current item (id 1) and the
      // already-linked item (id 2) are excluded; Gamma is the only candidate.
      expect(find.byType(SelectLinkedItemsPage), findsOneWidget);
      expect(find.text('Gamma'), findsOneWidget);
      expect(find.text('Beta'), findsNothing);
    });

    testWidgets('returning true reloads the detail page with the new links', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'))
        ..allItems = [Item(id: 2, title: 'Beta'), Item(id: 3, title: 'Gamma')];

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // Initially no linked items.
      expect(find.text('No linked items'), findsOneWidget);

      // Open the selection page.
      await tester.tap(find.byTooltip('Add linked items'));
      await tester.pumpAndSettle();

      // Select Gamma and save.
      await tester.tap(find.text('Gamma'));
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      // updateItemLinks was called to add Gamma (id 3).
      expect(service.updateItemLinksCalls, hasLength(1));
      expect(service.updateItemLinksCalls.single.id, 1);
      expect(service.updateItemLinksCalls.single.add, [3]);
      // The selection page popped and the detail page reloaded, now showing
      // the newly linked item.
      expect(find.byType(SelectLinkedItemsPage), findsNothing);
      expect(find.text('Gamma'), findsOneWidget);
      expect(find.text('No linked items'), findsNothing);
    });
  });

  group('ItemDetailPage blocker removal', () {
    testWidgets('tapping the remove icon optimistically removes the blocker', (
      tester,
    ) async {
      final item = Item(
        id: 1,
        title: 'Blocked',
        blockers: [
          Blocker(id: 10, description: 'waiting on infra'),
          Blocker(id: 11, description: 'missing spec'),
        ],
      );
      final service = _FakeItemService(item: item);

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // Both blockers are present initially.
      expect(find.text('waiting on infra'), findsOneWidget);
      expect(find.text('missing spec'), findsOneWidget);

      // Tap the remove icon on the 'waiting on infra' row (keyed by blocker id).
      await tester.tap(find.byKey(const ValueKey('remove-blocker-10')));
      await tester.pumpAndSettle();

      // The blocker row disappeared immediately (optimistic); the other stays.
      expect(find.text('waiting on infra'), findsNothing);
      expect(find.text('missing spec'), findsOneWidget);
      // deleteBlocker was called with the blocker id.
      expect(service.deleteBlockerCalls, [10]);
      // A success SnackBar was shown.
      expect(find.text('Blocker removed'), findsOneWidget);
    });

    testWidgets('a failed removal shows a SnackBar and reverts the blocker', (
      tester,
    ) async {
      final item = Item(
        id: 1,
        title: 'Blocked',
        blockers: [Blocker(id: 10, description: 'waiting on infra')],
      );
      final service = _FakeItemService(item: item)
        ..deleteBlockerError = ItemException('server says no');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('remove-blocker-10')));
      await tester.pumpAndSettle();

      // The failure SnackBar is shown with the localised message.
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Failed to remove blocker'), findsOneWidget);
      // The blocker reappeared after the reload reverted the optimistic removal.
      expect(find.text('waiting on infra'), findsOneWidget);
      // deleteBlocker was attempted.
      expect(service.deleteBlockerCalls, [10]);
      // getItem was called again to revert (initial load + reload on failure).
      expect(service.getItemCalls, [1, 1]);
    });
  });

  group('ItemDetailPage add blocker', () {
    testWidgets('typing and sending adds a blocker and refreshes the list', (
      tester,
    ) async {
      final item = Item(
        id: 1,
        title: 'Blocked',
        blockers: [Blocker(id: 10, description: 'waiting on infra')],
      );
      final service = _FakeItemService(item: item);

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      // The add-blocker field is present alongside the existing blocker row.
      expect(find.byKey(const Key('add-blocker-field')), findsOneWidget);
      expect(find.text('waiting on infra'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('add-blocker-field')),
        'missing spec',
      );
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('add-blocker-field')),
          matching: find.byIcon(Icons.send),
        ),
      );
      await tester.pumpAndSettle();

      // createBlocker was called with the typed description.
      expect(service.createBlockerCalls, [
        (itemId: 1, description: 'missing spec'),
      ]);
      // The text field was cleared.
      final field = tester.widget<TextField>(
        find.byKey(const Key('add-blocker-field')),
      );
      expect(field.controller!.text, isEmpty);
      // The new blocker appears in the list alongside the existing one.
      expect(find.text('missing spec'), findsOneWidget);
      expect(find.text('waiting on infra'), findsOneWidget);
      // A success SnackBar was shown.
      expect(find.text('Blocker added'), findsOneWidget);
      // getItem was called twice: initial load + reload after add.
      expect(service.getItemCalls, [1, 1]);
    });

    testWidgets(
      'submitting an empty description shows an error and does not add',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 1, title: 'Blocked'));

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        // Submit with an empty field. The blockers section may be off-screen
        // because the page content is taller than the viewport, so scroll it
        // into view first, then tap the send icon to trigger validation.
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('add-blocker-field')), '');
        await tester.tap(
          find.descendant(
            of: find.byKey(const Key('add-blocker-field')),
            matching: find.byIcon(Icons.send),
          ),
        );
        await tester.pump();

        // The validation error is shown (the field's errorText, not the hint).
        final field = tester.widget<TextField>(
          find.byKey(const Key('add-blocker-field')),
        );
        expect(field.decoration!.errorText, 'Enter a blocker');
        expect(service.createBlockerCalls, isEmpty);
      },
    );

    testWidgets('a failed create shows a SnackBar', (tester) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Blocked'))
        ..createBlockerError = ItemException('server says no');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('add-blocker-field')),
        'missing spec',
      );
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('add-blocker-field')),
          matching: find.byIcon(Icons.send),
        ),
      );
      await tester.pumpAndSettle();

      // The failure SnackBar is shown with the localised message.
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Failed to create blocker'), findsOneWidget);
      // createBlocker was attempted.
      expect(service.createBlockerCalls, [
        (itemId: 1, description: 'missing spec'),
      ]);
    });
  });

  group('ItemDetailPage linked item status icons', () {
    testWidgets(
      'renders a status icon per linked item (done/triaged/untriaged)',
      (tester) async {
        final item = Item(
          id: 1,
          title: 'Alpha',
          linkedItems: [
            Item(id: 2, title: 'triaged', priority: 1.0),
            Item(id: 3, title: 'untriaged'),
            Item(id: 4, title: 'done item', done: true),
          ],
        );
        final service = _FakeItemService(item: item);

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        // Each linked row is a Row containing the status icon, the title, and a
        // remove button keyed by 'remove-link-<id>'. Scope the icon lookup to the
        // Row ancestor of that remove button so the title's own status icon (in
        // the AppBar) and other rows don't match.

        // Done → check_circle_outline.
        expect(
          find.descendant(
            of: find.ancestor(
              of: find.byKey(const ValueKey('remove-link-4')),
              matching: find.byType(Row),
            ),
            matching: find.byIcon(Icons.check_circle_outline),
          ),
          findsOneWidget,
        );
        // Triaged (has priority) → low_priority.
        expect(
          find.descendant(
            of: find.ancestor(
              of: find.byKey(const ValueKey('remove-link-2')),
              matching: find.byType(Row),
            ),
            matching: find.byIcon(Icons.low_priority),
          ),
          findsOneWidget,
        );
        // Untriaged (no priority, not done) → radio_button_unchecked.
        expect(
          find.descendant(
            of: find.ancestor(
              of: find.byKey(const ValueKey('remove-link-3')),
              matching: find.byType(Row),
            ),
            matching: find.byIcon(Icons.radio_button_unchecked),
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('ItemDetailPage linked item removal', () {
    testWidgets(
      'tapping the remove icon optimistically removes the linked item',
      (tester) async {
        final item = Item(
          id: 1,
          title: 'Alpha',
          linkedItems: [
            Item(id: 2, title: 'Beta'),
            Item(id: 3, title: 'Gamma'),
          ],
        );
        final service = _FakeItemService(item: item);

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        // Both linked items are present initially.
        expect(find.text('Beta'), findsOneWidget);
        expect(find.text('Gamma'), findsOneWidget);

        // Tap the remove icon on the 'Beta' row (keyed by linked item id).
        await tester.tap(find.byKey(const ValueKey('remove-link-2')));
        await tester.pumpAndSettle();

        // The linked row disappeared immediately (optimistic); Gamma stays.
        expect(find.text('Beta'), findsNothing);
        expect(find.text('Gamma'), findsOneWidget);
        // updateItemLinks was called to remove Beta (id 2).
        expect(service.updateItemLinksCalls, hasLength(1));
        expect(service.updateItemLinksCalls.single.id, 1);
        expect(service.updateItemLinksCalls.single.add, isEmpty);
        expect(service.updateItemLinksCalls.single.remove, [2]);
        // A success SnackBar was shown.
        expect(find.text('Linked item removed'), findsOneWidget);
      },
    );

    testWidgets('a failed removal shows a SnackBar and reverts the linked item', (
      tester,
    ) async {
      final item = Item(
        id: 1,
        title: 'Alpha',
        linkedItems: [Item(id: 2, title: 'Beta')],
      );
      final service = _FakeItemService(item: item)
        ..updateItemLinksError = ItemException('server says no');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('remove-link-2')));
      await tester.pumpAndSettle();

      // The failure SnackBar is shown with the localised message.
      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.textContaining('Failed to remove linked item'),
        findsOneWidget,
      );
      // The linked item reappeared after the reload reverted the optimistic removal.
      expect(find.text('Beta'), findsOneWidget);
      // updateItemLinks was attempted.
      expect(service.updateItemLinksCalls, hasLength(1));
      // getItem was called again to revert (initial load + reload on failure).
      expect(service.getItemCalls, [1, 1]);
    });
  });

  group('ItemDetailPage edit item', () {
    testWidgets(
      'has no FloatingActionButton and shows title and description edit buttons',
      (tester) async {
        final service = _FakeItemService(
          item: Item(id: 1, title: 'Editable', description: 'Some text'),
        );

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        expect(find.byType(FloatingActionButton), findsNothing);
        expect(find.byKey(const Key('edit-title-button')), findsOneWidget);
        expect(
          find.byKey(const Key('edit-description-button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'shows the description edit button when the description is empty',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 1, title: 'Editable'));

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('edit-description-button')),
          findsOneWidget,
        );
      },
    );

    testWidgets('tapping the description edit button pushes EditItemPage', (
      tester,
    ) async {
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Old title', description: 'Old description'),
      );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('edit-description-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditItemPage), findsOneWidget);
    });

    testWidgets(
      'tapping the title edit button pushes EditItemPage pre-populated',
      (tester) async {
        final service = _FakeItemService(
          item: Item(id: 1, title: 'Old title', description: 'Old description'),
        );

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('edit-title-button')));
        await tester.pumpAndSettle();

        // The edit page is on stage with the current values pre-populated.
        expect(find.byType(EditItemPage), findsOneWidget);
        expect(find.text('Old title'), findsOneWidget);
        expect(find.text('Old description'), findsOneWidget);
      },
    );

    testWidgets(
      'saving on the edit page reloads the detail page with the new title',
      (tester) async {
        final service = _FakeItemService(
          item: Item(id: 1, title: 'Old title', description: 'Old description'),
        );

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        // Open the edit page.
        await tester.tap(find.byKey(const Key('edit-title-button')));
        await tester.pumpAndSettle();

        // Replace the title and save.
        await tester.enterText(find.byType(TextField).first, 'New title');
        await tester.pump();
        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();

        // The edit page popped and the detail page reloaded with the new title
        // in its AppBar.
        expect(find.byType(EditItemPage), findsNothing);
        expect(find.widgetWithText(AppBar, 'New title'), findsOneWidget);
        expect(service.updateItemCalls, hasLength(1));
        expect(service.updateItemCalls.single.title, 'New title');
      },
    );
  });

  group('ItemDetailPage completion', () {
    testWidgets(
      'shows a green Complete and an orange Return-to-untriaged button for a triaged item',
      (tester) async {
        final service = _FakeItemService(
          item: Item(id: 1, title: 'Triaged', priority: 10),
        );

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        final complete = find.byKey(const ValueKey('complete-item-button'));
        expect(complete, findsOneWidget);
        // The Complete button is filled and green.
        final completeFilled = tester.widget<FilledButton>(complete);
        expect(
          completeFilled.style?.backgroundColor?.resolve(<WidgetState>{}),
          Colors.green,
        );
        expect(find.text('Complete'), findsOneWidget);

        // A triaged item also shows the orange Return-to-untriaged button
        // stacked beneath the Complete button.
        final untriage = find.byKey(
          const ValueKey('return-to-untriaged-button'),
        );
        expect(untriage, findsOneWidget);
        final untriageFilled = tester.widget<FilledButton>(untriage);
        expect(
          untriageFilled.style?.backgroundColor?.resolve(<WidgetState>{}),
          Colors.orange,
        );
        expect(find.text('Return to untriaged'), findsOneWidget);
      },
    );

    testWidgets('does not show the Complete button for an untriaged item', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Untriaged'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('complete-item-button')), findsNothing);
      expect(
        find.byKey(const ValueKey('return-to-untriaged-button')),
        findsNothing,
      );
      // No bottom navigation bar at all for an untriaged item.
      expect(find.byType(BottomAppBar), findsNothing);
    });

    testWidgets(
      'shows an orange Return to untriaged button for a completed (done) item',
      (tester) async {
        final service = _FakeItemService(
          item: Item(id: 1, title: 'Done', done: true),
        );

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        final button = find.byKey(const ValueKey('return-to-untriaged-button'));
        expect(button, findsOneWidget);
        // The Return-to-untriaged button is orange for done items too.
        final filled = tester.widget<FilledButton>(button);
        expect(
          filled.style?.backgroundColor?.resolve(<WidgetState>{}),
          Colors.orange,
        );
        expect(find.text('Return to untriaged'), findsOneWidget);
        // The Complete button is not shown for a done item.
        expect(
          find.byKey(const ValueKey('complete-item-button')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'tapping Complete calls setItemDone(id, true) and shows a confirmation',
      (tester) async {
        final service = _FakeItemService(
          item: Item(id: 7, title: 'Triaged', priority: 5),
        );

        await tester.pumpWidget(_harness(service: service, itemId: 7));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('complete-item-button')));
        await tester.pumpAndSettle();

        expect(service.setItemDoneCalls, [(id: 7, done: true)]);
        // A confirmation SnackBar is shown.
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.textContaining('Item completed'), findsOneWidget);
        // After the optimistic update plus reload, the item is done so the
        // Return-to-untriaged button replaces the Complete button.
        expect(
          find.byKey(const ValueKey('complete-item-button')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('return-to-untriaged-button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'tapping Complete invokes onItemChanged once on a successful completion',
      (tester) async {
        final service = _FakeItemService(
          item: Item(id: 7, title: 'Triaged', priority: 5),
        );
        var changedCalls = 0;

        await tester.pumpWidget(
          _harness(
            service: service,
            itemId: 7,
            onItemChanged: () => changedCalls++,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('complete-item-button')));
        await tester.pumpAndSettle();

        // The parent-list refresh callback fires exactly once after success.
        expect(changedCalls, 1);
      },
    );

    testWidgets(
      'tapping Return to untriaged calls setItemDone(id, false) and shows a confirmation',
      (tester) async {
        final service = _FakeItemService(
          item: Item(id: 7, title: 'Done', done: true),
        );

        await tester.pumpWidget(_harness(service: service, itemId: 7));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('return-to-untriaged-button')),
        );
        await tester.pumpAndSettle();

        expect(service.setItemDoneCalls, [(id: 7, done: false)]);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.textContaining('Returned to untriaged'), findsOneWidget);
        // After the optimistic update plus reload, the item is no longer done
        // and has no priority, so no bottom button is shown.
        expect(
          find.byKey(const ValueKey('return-to-untriaged-button')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('complete-item-button')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'tapping Return to untriaged on a triaged item calls setItemDone(id, false) and drops it from the bottom bar',
      (tester) async {
        final service = _FakeItemService(
          item: Item(id: 7, title: 'Triaged', priority: 5),
        );

        await tester.pumpWidget(_harness(service: service, itemId: 7));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('return-to-untriaged-button')),
        );
        await tester.pumpAndSettle();

        // The untriage action reuses setItemDone(id, false); the server clears
        // the priority as a side effect.
        expect(service.setItemDoneCalls, [(id: 7, done: false)]);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.textContaining('Returned to untriaged'), findsOneWidget);
        // After the optimistic update plus reload, the item is no longer done
        // and has no priority, so neither bottom button is shown.
        expect(
          find.byKey(const ValueKey('return-to-untriaged-button')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('complete-item-button')),
          findsNothing,
        );
      },
    );

    testWidgets('shows an error SnackBar and reverts when completing fails', (
      tester,
    ) async {
      final service = _FakeItemService(
        item: Item(id: 7, title: 'Triaged', priority: 5),
      );
      service.setItemDoneError = ItemException('server explosion');

      await tester.pumpWidget(_harness(service: service, itemId: 7));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('complete-item-button')));
      await tester.pumpAndSettle();

      // The setItemDone call was attempted.
      expect(service.setItemDoneCalls, [(id: 7, done: true)]);
      // The failure SnackBar is shown with the localised message.
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Failed to complete item'), findsOneWidget);
      // After the reload reverts the optimistic change, the Complete button
      // is shown again (the fake did not flip done because it threw).
      expect(
        find.byKey(const ValueKey('complete-item-button')),
        findsOneWidget,
      );
    });

    testWidgets('a failed setItemDone does not invoke onItemChanged', (
      tester,
    ) async {
      final service = _FakeItemService(
        item: Item(id: 7, title: 'Triaged', priority: 5),
      );
      service.setItemDoneError = ItemException('server explosion');
      var changedCalls = 0;

      await tester.pumpWidget(
        _harness(
          service: service,
          itemId: 7,
          onItemChanged: () => changedCalls++,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('complete-item-button')));
      await tester.pumpAndSettle();

      // The call was attempted but failed; the list-refresh callback must
      // not fire (no change to refresh).
      expect(service.setItemDoneCalls, [(id: 7, done: true)]);
      expect(changedCalls, 0);
    });
  });

  group('ItemDetailPage triage', () {
    testWidgets(
      'shows a green Make-top-priority and a grey-green Make-low-priority button for an untriaged item',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 1, title: 'Untriaged'));

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        final top = find.byKey(const ValueKey('make-top-priority-button'));
        expect(top, findsOneWidget);
        final topFilled = tester.widget<FilledButton>(top);
        expect(
          topFilled.style?.backgroundColor?.resolve(<WidgetState>{}),
          Colors.green,
        );
        expect(find.text('Make top priority'), findsOneWidget);

        final low = find.byKey(const ValueKey('make-low-priority-button'));
        expect(low, findsOneWidget);
        final lowFilled = tester.widget<FilledButton>(low);
        expect(
          lowFilled.style?.backgroundColor?.resolve(<WidgetState>{}),
          const Color(0xFF8FBC8F),
        );
        expect(find.text('Make low priority'), findsOneWidget);

        // The complete / return-to-untriaged buttons are not shown for an
        // untriaged item.
        expect(
          find.byKey(const ValueKey('complete-item-button')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('return-to-untriaged-button')),
          findsNothing,
        );
      },
    );

    testWidgets('does not show triage buttons for a triaged item', (
      tester,
    ) async {
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Triaged', priority: 10),
      );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('make-top-priority-button')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('make-low-priority-button')),
        findsNothing,
      );
    });

    testWidgets(
      'tapping Make top priority calls moveItem(id, top: true) and shows a confirmation',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 7, title: 'Untriaged'));

        await tester.pumpWidget(_harness(service: service, itemId: 7));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('make-top-priority-button')),
        );
        await tester.pumpAndSettle();

        expect(service.moveItemCalls, [(id: 7, top: true, bottom: false)]);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.textContaining('top of the priority list'), findsOneWidget);
        // After the reload the item is triaged (has priority), so the triage
        // buttons are replaced by the complete / return-to-untriaged buttons.
        expect(
          find.byKey(const ValueKey('make-top-priority-button')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('make-low-priority-button')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('complete-item-button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'tapping Make low priority calls moveItem(id, bottom: true) and shows a confirmation',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 7, title: 'Untriaged'));

        await tester.pumpWidget(_harness(service: service, itemId: 7));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('make-low-priority-button')),
        );
        await tester.pumpAndSettle();

        expect(service.moveItemCalls, [(id: 7, top: false, bottom: true)]);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(
          find.textContaining('bottom of the priority list'),
          findsOneWidget,
        );
        // After the reload the item is triaged, so the triage buttons are gone.
        expect(
          find.byKey(const ValueKey('make-low-priority-button')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('make-top-priority-button')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'shows an error SnackBar and keeps the buttons when triage fails',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 7, title: 'Untriaged'));
        service.moveItemError = ItemException('server explosion');

        await tester.pumpWidget(_harness(service: service, itemId: 7));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('make-top-priority-button')),
        );
        await tester.pumpAndSettle();

        expect(service.moveItemCalls, [(id: 7, top: true, bottom: false)]);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(
          find.textContaining('Failed to make top priority'),
          findsOneWidget,
        );
        // The triage buttons remain after the failure (the fake did not flip
        // priority because it threw).
        expect(
          find.byKey(const ValueKey('make-top-priority-button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'tapping Make top priority invokes onItemChanged once on success',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 7, title: 'Untriaged'));
        var changedCalls = 0;

        await tester.pumpWidget(
          _harness(
            service: service,
            itemId: 7,
            onItemChanged: () => changedCalls++,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('make-top-priority-button')),
        );
        await tester.pumpAndSettle();

        expect(service.moveItemCalls, [(id: 7, top: true, bottom: false)]);
        expect(changedCalls, 1);
      },
    );

    testWidgets('a failed triage does not invoke onItemChanged', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 7, title: 'Untriaged'));
      service.moveItemError = ItemException('server explosion');
      var changedCalls = 0;

      await tester.pumpWidget(
        _harness(
          service: service,
          itemId: 7,
          onItemChanged: () => changedCalls++,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('make-top-priority-button')));
      await tester.pumpAndSettle();

      expect(service.moveItemCalls, [(id: 7, top: true, bottom: false)]);
      expect(changedCalls, 0);
    });
  });

  group('ItemDetailPage delete', () {
    testWidgets(
      'shows a red Delete button for an untriaged item alongside the triage buttons',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 1, title: 'Untriaged'));

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        final delete = find.byKey(const ValueKey('delete-item-button'));
        expect(delete, findsOneWidget);
        final filled = tester.widget<FilledButton>(delete);
        expect(
          filled.style?.backgroundColor?.resolve(<WidgetState>{}),
          Theme.of(tester.element(delete)).colorScheme.error,
        );
        expect(find.text('Delete'), findsWidgets);
      },
    );

    testWidgets('does not show the Delete button for a triaged item', (
      tester,
    ) async {
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Triaged', priority: 10),
      );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('delete-item-button')), findsNothing);
    });

    testWidgets('does not show the Delete button for a done item', (
      tester,
    ) async {
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Done', done: true),
      );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('delete-item-button')), findsNothing);
    });

    testWidgets('tapping Delete opens a confirmation dialog', (tester) async {
      final service = _FakeItemService(item: Item(id: 7, title: 'Untriaged'));

      await tester.pumpWidget(_harness(service: service, itemId: 7));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('delete-item-button')));
      await tester.pumpAndSettle();

      // The confirmation dialog is showing; no service call yet.
      expect(find.text('Delete this item?'), findsOneWidget);
      expect(service.deleteItemCalls, isEmpty);
    });

    testWidgets(
      'confirming the dialog calls deleteItem, invokes onItemChanged, and pops',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 7, title: 'Untriaged'));
        var changedCalls = 0;

        await tester.pumpWidget(
          _harness(
            service: service,
            itemId: 7,
            onItemChanged: () => changedCalls++,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('delete-item-button')));
        await tester.pumpAndSettle();

        // Confirm the dialog. The dialog's confirm button is the second action
        // (a FilledButton labelled Delete) inside the AlertDialog.
        await tester.tap(find.widgetWithText(FilledButton, 'Delete').last);
        await tester.pump();
        await tester.pumpAndSettle();

        expect(service.deleteItemCalls, [7]);
        expect(changedCalls, 1);
        // The page has popped back to the caller.
        expect(find.byType(ItemDetailPage), findsNothing);
      },
    );

    testWidgets('cancelling the dialog does not call deleteItem', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 7, title: 'Untriaged'));

      await tester.pumpWidget(_harness(service: service, itemId: 7));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('delete-item-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(service.deleteItemCalls, isEmpty);
      // The page is still visible.
      expect(find.byType(ItemDetailPage), findsOneWidget);
    });

    testWidgets(
      'a failed delete shows an error SnackBar and stays on the page',
      (tester) async {
        final service = _FakeItemService(item: Item(id: 7, title: 'Untriaged'));
        service.deleteItemError = ItemException('item has linked items');

        await tester.pumpWidget(_harness(service: service, itemId: 7));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('delete-item-button')));
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(FilledButton, 'Delete').last);
        await tester.pumpAndSettle();

        expect(service.deleteItemCalls, [7]);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.textContaining('Failed to delete item'), findsOneWidget);
        // The page is still visible because the delete was rejected.
        expect(find.byType(ItemDetailPage), findsOneWidget);
      },
    );
  });

  group('ItemDetailPage non-gRPC failures', () {
    testWidgets('a failed item load shows the error', (tester) async {
      final service = _FakeItemService(error: StateError('kaput'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to load item: Bad state: kaput'),
        findsOneWidget,
      );
    });

    testWidgets('a failed comment load shows the error', (tester) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Talk'))
        .._commentsError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to load comments: Bad state: kaput'),
        findsOneWidget,
      );
    });

    testWidgets('a failed label catalogue load is reported on Add label', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Tagged'))
        .._listLabelsError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Add label'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Failed to add label: Failed to load labels: Bad state: kaput',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a failed effort catalogue load is reported on Edit effort', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'))
        .._listEffortsError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit effort'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Failed to set effort: Failed to load efforts: Bad state: kaput',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a failed blocker create is reported', (tester) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Blocked'))
        ..createBlockerError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('add-blocker-field')),
        'missing spec',
      );
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('add-blocker-field')),
          matching: find.byIcon(Icons.send),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Failed to create blocker: Bad state: kaput'),
        findsOneWidget,
      );
    });

    testWidgets('a failed label removal is reported', (tester) async {
      final service = _FakeItemService(
        item: Item(
          id: 1,
          title: 'Tagged',
          labels: [Label(id: 1, name: 'work')],
        ),
      )..updateItemLabelsError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.widgetWithText(InputChip, 'work'),
          matching: find.byIcon(Icons.close),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to remove label: Bad state: kaput'),
        findsOneWidget,
      );
      expect(find.widgetWithText(InputChip, 'work'), findsOneWidget);
    });

    testWidgets('a failed label add is reported', (tester) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Tagged'))
        ..allLabels = [Label(id: 2, name: 'urgent')]
        ..updateItemLabelsError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Add label'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('urgent'));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to add label: Bad state: kaput'),
        findsOneWidget,
      );
      expect(find.widgetWithText(InputChip, 'urgent'), findsNothing);
    });

    testWidgets('a failed effort change is reported', (tester) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'))
        ..allEfforts = [Effort(id: 2, name: 'low')]
        ..setItemEffortError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit effort'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('low'));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to set effort: Bad state: kaput'),
        findsOneWidget,
      );
    });

    testWidgets('a failed blocker removal is reported', (tester) async {
      final service = _FakeItemService(
        item: Item(
          id: 1,
          title: 'Blocked',
          blockers: [Blocker(id: 10, description: 'waiting on infra')],
        ),
      )..deleteBlockerError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('remove-blocker-10')));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to remove blocker: Bad state: kaput'),
        findsOneWidget,
      );
      expect(find.text('waiting on infra'), findsOneWidget);
    });

    testWidgets('a failed linked item removal is reported', (tester) async {
      final service = _FakeItemService(
        item: Item(
          id: 1,
          title: 'Alpha',
          linkedItems: [Item(id: 2, title: 'Beta')],
        ),
      )..updateItemLinksError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('remove-link-2')));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to remove linked item: Bad state: kaput'),
        findsOneWidget,
      );
      expect(find.text('Beta'), findsOneWidget);
    });

    testWidgets('a failed due date clear is reported', (tester) async {
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Alpha')
          ..dueDate = Timestamp.fromDateTime(DateTime(2024, 3, 15)),
      )..updateItemDueDateError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Clear due date'));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to update due date: Bad state: kaput'),
        findsOneWidget,
      );
      expect(find.text('2024-03-15'), findsOneWidget);
    });

    testWidgets('a failed calendar event clear is reported', (tester) async {
      const eventUrl = 'https://calendar.google.com/calendar/event?eid=abc';
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Alpha', calendarEventUrl: eventUrl),
      )..updateItemCalendarEventError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Clear calendar event'));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to update calendar event: Bad state: kaput'),
        findsOneWidget,
      );
      expect(find.text(eventUrl), findsOneWidget);
    });

    testWidgets('a failed calendar event edit is reported', (tester) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'))
        ..updateItemCalendarEventError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit calendar event'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('calendar-event-field')),
        'https://example.com',
      );
      await tester.tap(find.byKey(const Key('save-calendar-event')));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to update calendar event: Bad state: kaput'),
        findsOneWidget,
      );
    });

    testWidgets('a failed completion is reported', (tester) async {
      final service = _FakeItemService(
        item: Item(id: 7, title: 'Triaged', priority: 5),
      )..setItemDoneError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 7));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('complete-item-button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to complete item: Bad state: kaput'),
        findsOneWidget,
      );
    });

    testWidgets('a failed top-priority triage is reported', (tester) async {
      final service = _FakeItemService(item: Item(id: 7, title: 'Untriaged'))
        ..moveItemError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 7));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('make-top-priority-button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to make top priority: Bad state: kaput'),
        findsOneWidget,
      );
    });

    testWidgets('a failed delete is reported', (tester) async {
      final service = _FakeItemService(item: Item(id: 7, title: 'Untriaged'))
        ..deleteItemError = StateError('kaput');

      await tester.pumpWidget(_harness(service: service, itemId: 7));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('delete-item-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete').last);
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to delete item: Bad state: kaput'),
        findsOneWidget,
      );
      expect(find.byType(ItemDetailPage), findsOneWidget);
    });
  });

  group('ItemDetailPage more failures', () {
    for (final (name, error, shown) in [
      ('gRPC', ItemException('server says no') as Object, 'server says no'),
      ('other', StateError('kaput'), 'Bad state: kaput'),
    ]) {
      testWidgets('a $name failure to add a comment is shown on the field', (
        tester,
      ) async {
        final service = _FakeItemService(item: Item(id: 1, title: 'Talk'))
          ..createCommentError = error;

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        // The comments section is at the bottom of the page.
        await tester.ensureVisible(find.byKey(const Key('add-comment-field')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('add-comment-field')),
          'fresh',
        );
        await tester.tap(
          find.descendant(
            of: find.byKey(const Key('add-comment-field')),
            matching: find.byIcon(Icons.send),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Failed to create comment: $shown'), findsOneWidget);
      });

      testWidgets('a $name failure to return to untriaged is reported', (
        tester,
      ) async {
        final service = _FakeItemService(
          item: Item(id: 7, title: 'Triaged', priority: 5),
        )..setItemDoneError = error;

        await tester.pumpWidget(_harness(service: service, itemId: 7));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('return-to-untriaged-button')),
        );
        await tester.pumpAndSettle();

        expect(service.setItemDoneCalls, [(id: 7, done: false)]);
        expect(
          find.text('Failed to return to untriaged: $shown'),
          findsOneWidget,
        );
      });

      testWidgets('a $name failure to make low priority is reported', (
        tester,
      ) async {
        final service = _FakeItemService(item: Item(id: 7, title: 'Untriaged'))
          ..moveItemError = error;

        await tester.pumpWidget(_harness(service: service, itemId: 7));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('make-low-priority-button')),
        );
        await tester.pumpAndSettle();

        expect(service.moveItemCalls, [(id: 7, top: false, bottom: true)]);
        expect(
          find.text('Failed to make low priority: $shown'),
          findsOneWidget,
        );
      });

      testWidgets('a $name failure to change the due date is reported', (
        tester,
      ) async {
        final service = _FakeItemService(
          item: Item(id: 1, title: 'Alpha')
            ..dueDate = Timestamp.fromDateTime(DateTime(2024, 3, 15)),
        )..updateItemDueDateError = error;

        await tester.pumpWidget(_harness(service: service, itemId: 1));
        await tester.pumpAndSettle();

        // The picker opens on the current due date; confirm it.
        await tester.tap(find.byTooltip('Edit due date'));
        await tester.pumpAndSettle();
        expect(find.text('March 2024'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        expect(
          service.updateItemDueDateCalls.single.dueDate,
          (DateTime(2024, 3, 15)),
        );
        expect(find.text('Failed to update due date: $shown'), findsOneWidget);
        expect(find.text('2024-03-15'), findsOneWidget);
      });
    }

    testWidgets('a failed label catalogue load is retried on Add label', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Tagged'))
        .._listLabelsError = ItemException('labels down');

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();
      expect(service.listLabelsCalls, hasLength(1));

      await tester.tap(find.byTooltip('Add label'));
      await tester.pumpAndSettle();

      // The catalogue was reloaded, failed again and the picker was aborted.
      expect(service.listLabelsCalls, hasLength(2));
      expect(find.byType(SimpleDialog), findsNothing);
      expect(find.text('Failed to add label: labels down'), findsOneWidget);
    });
  });

  group('ItemDetailPage comments', () {
    testWidgets('shows a spinner while the comments load', (tester) async {
      final gate = Completer<void>();
      final service = _FakeItemService(item: Item(id: 1, title: 'Talk'))
        ..comments = [Comment(id: 1, body: 'remark')]
        ..listCommentsGate = gate;

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pump();
      await tester.pump();

      expect(find.text('Talk'), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('remark'), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('remark'), findsOneWidget);
    });

    testWidgets('disables the comment field while adding', (tester) async {
      final gate = Completer<void>();
      final service = _FakeItemService(item: Item(id: 1, title: 'Talk'))
        ..createCommentGate = gate;

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      final field = find.byKey(const Key('add-comment-field'));
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.enterText(field, 'fresh');
      await tester.tap(
        find.descendant(of: field, matching: find.byIcon(Icons.send)),
      );
      await tester.pump();

      expect(tester.widget<TextField>(field).enabled, isFalse);

      gate.complete();
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(field).enabled, isTrue);
      expect(find.text('fresh'), findsOneWidget);
    });

    testWidgets('orders comments with the same second by nanos then id', (
      tester,
    ) async {
      Timestamp at(int nanos) => Timestamp(seconds: Int64(100), nanos: nanos);
      final service = _FakeItemService(item: Item(id: 1, title: 'Talk'))
        ..comments = [
          Comment(id: 1, body: 'early', createdAt: at(5)),
          Comment(id: 2, body: 'late low id', createdAt: at(9)),
          Comment(id: 3, body: 'late high id', createdAt: at(9)),
        ];

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      double top(String body) =>
          tester.getRect(find.widgetWithText(Card, body)).top;
      expect(top('late high id'), lessThan(top('late low id')));
      expect(top('late low id'), lessThan(top('early')));
    });

    testWidgets('copies a comment body to the clipboard', (tester) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Talk'))
        ..comments = [Comment(id: 1, body: 'remark')];

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      final copy = find.descendant(
        of: find.widgetWithText(Card, 'remark'),
        matching: find.byIcon(Icons.copy),
      );
      await tester.ensureVisible(copy);
      await tester.pumpAndSettle();
      await tester.tap(copy);
      await tester.pump();

      expect(find.text('Copied to clipboard'), findsOneWidget);
    });
  });

  group('ItemDetailPage links', () {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final launched = <String>[];

    /// Answers url_launcher's `launch` call with [handler].
    void mockLauncher(Future<Object?> Function(MethodCall call) handler) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) {
            if (call.method == 'launch') {
              launched.add((call.arguments as Map)['url'] as String);
            }
            return handler(call);
          });
    }

    setUp(launched.clear);
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    Future<void> tapCalendarLink(WidgetTester tester, String url) async {
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Alpha', calendarEventUrl: url),
      );
      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('calendar-event-link')));
      await tester.pumpAndSettle();
    }

    const eventUrl = 'https://calendar.google.com/calendar/event?eid=abc';

    testWidgets('tapping the calendar event opens it', (tester) async {
      mockLauncher((_) async => true);

      await tapCalendarLink(tester, eventUrl);

      expect(launched, [eventUrl]);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('tapping the GitHub issue opens it', (tester) async {
      mockLauncher((_) async => true);
      const issueUrl = 'https://github.com/alexhokl/todo-cli/issues/12';
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Alpha', githubIssueUrl: issueUrl),
      );
      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('github-issue-link')));
      await tester.pumpAndSettle();

      expect(launched, [issueUrl]);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a link the platform does not open is reported', (
      tester,
    ) async {
      mockLauncher((_) async => false);

      await tapCalendarLink(tester, eventUrl);

      expect(launched, [eventUrl]);
      expect(find.text('Failed to open link: not launched'), findsOneWidget);
    });

    testWidgets('a launch error is reported', (tester) async {
      mockLauncher((_) async => throw PlatformException(code: 'boom'));

      await tapCalendarLink(tester, eventUrl);

      expect(
        find.textContaining('Failed to open link: PlatformException(boom'),
        findsOneWidget,
      );
    });

    testWidgets('an invalid url is reported without launching', (tester) async {
      mockLauncher((_) async => true);

      await tapCalendarLink(tester, 'http://[');

      expect(launched, isEmpty);
      expect(find.text('Failed to open link: invalid url'), findsOneWidget);
    });

    testWidgets('an empty markdown link is reported without launching', (
      tester,
    ) async {
      mockLauncher((_) async => true);
      final service = _FakeItemService(
        item: Item(id: 1, title: 'Alpha', description: '[nowhere]()'),
      );

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('nowhere', findRichText: true));
      await tester.pumpAndSettle();

      expect(launched, isEmpty);
      expect(find.text('Failed to open link: empty link'), findsOneWidget);
    });
  });

  group('ItemDetailPage editing', () {
    testWidgets('the description edit button opens the edit page', (
      tester,
    ) async {
      final service = _FakeItemService(item: Item(id: 1, title: 'Bare'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();
      expect(find.text('No description'), findsOneWidget);

      await tester.tap(find.byKey(const Key('edit-description-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditItemPage), findsOneWidget);
    });

    testWidgets('submitting the calendar event field saves it', (tester) async {
      const eventUrl = 'https://calendar.google.com/calendar/event?eid=abc';
      final service = _FakeItemService(item: Item(id: 1, title: 'Alpha'));

      await tester.pumpWidget(_harness(service: service, itemId: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit calendar event'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('calendar-event-field')),
        eventUrl,
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(service.updateItemCalendarEventCalls.single.url, eventUrl);
      expect(find.text('Calendar event updated'), findsOneWidget);
    });
  });

  group('ItemDetailPage own service', () {
    testWidgets('builds its own service from the settings', (tester) async {
      setUpUnreachableBackend();
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ItemDetailPage(itemId: 1),
        ),
      );

      await pumpUntilFound(tester, find.textContaining('gRPC error'));

      expect(find.textContaining('gRPC error'), findsOneWidget);
      await unmountPage(tester);
    });
  });
}
