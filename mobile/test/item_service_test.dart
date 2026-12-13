import 'dart:io';

import 'package:flutter_helper/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:protobuf/protobuf.dart';
import 'package:protobuf/well_known_types/google/protobuf/empty.pb.dart';
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart';
import 'package:todo/proto/item.pbgrpc.dart';
import 'package:todo/services/item_service.dart';

/// In-process implementation of the todo gRPC service. Every handler records
/// the request it received and either returns a canned response or, when
/// [error] is set, fails with that [GrpcError]. Running it on a loopback port
/// lets the tests exercise [ItemService] end to end over a real channel.
class _FakeItemServer extends ItemServiceBase {
  /// Requests received, in order.
  final List<GeneratedMessage> requests = [];

  /// When set, every handler throws this error instead of responding.
  GrpcError? error;

  /// The request received last, cast to the expected type.
  T last<T extends GeneratedMessage>() => requests.last as T;

  Future<R> _handle<R>(GeneratedMessage request, R response) async {
    requests.add(request);
    if (error != null) {
      throw error!;
    }
    return response;
  }

  @override
  Future<ListItemsResponse> listItems(
    ServiceCall call,
    ListItemsRequest request,
  ) => _handle(
    request,
    ListItemsResponse(
      active: [Item(id: 1, title: 'active')],
      completed: [Item(id: 2, title: 'done', done: true)],
    ),
  );

  @override
  Future<Item> createItem(ServiceCall call, CreateItemRequest request) =>
      _handle(request, Item(id: 10, title: request.title));

  @override
  Future<Item> getItem(ServiceCall call, GetItemRequest request) =>
      _handle(request, Item(id: request.id, title: 'item ${request.id}'));

  @override
  Future<Empty> deleteItem(ServiceCall call, DeleteItemRequest request) =>
      _handle(request, Empty());

  @override
  Future<Item> moveItem(ServiceCall call, MoveItemRequest request) =>
      _handle(request, Item(id: request.id));

  @override
  Future<Item> setItemDone(ServiceCall call, SetItemDoneRequest request) =>
      _handle(request, Item(id: request.id, done: request.done));

  @override
  Future<Item> updateItemLabels(
    ServiceCall call,
    UpdateItemLabelsRequest request,
  ) => _handle(request, Item(id: request.id));

  @override
  Future<Item> updateItemLinks(
    ServiceCall call,
    UpdateItemLinksRequest request,
  ) => _handle(request, Item(id: request.id));

  @override
  Future<Item> updateItemDueDate(
    ServiceCall call,
    UpdateItemDueDateRequest request,
  ) => _handle(request, Item(id: request.id));

  @override
  Future<Item> updateItemCalendarEvent(
    ServiceCall call,
    UpdateItemCalendarEventRequest request,
  ) => _handle(
    request,
    Item(id: request.id, calendarEventUrl: request.calendarEventUrl),
  );

  @override
  Future<Item> updateItemGithubIssue(
    ServiceCall call,
    UpdateItemGithubIssueRequest request,
  ) => _handle(
    request,
    Item(id: request.id, githubIssueUrl: request.githubIssueUrl),
  );

  @override
  Future<Item> updateItem(ServiceCall call, UpdateItemRequest request) =>
      _handle(
        request,
        Item(
          id: request.id,
          title: request.title,
          description: request.description,
        ),
      );

  @override
  Future<Item> setItemEffort(ServiceCall call, SetItemEffortRequest request) =>
      _handle(request, Item(id: request.id));

  @override
  Future<ListLabelsResponse> listLabels(
    ServiceCall call,
    ListLabelsRequest request,
  ) => _handle(
    request,
    ListLabelsResponse(
      labels: [
        Label(id: 1, name: 'home'),
        Label(id: 2, name: 'work'),
      ],
    ),
  );

  @override
  Future<Label> createLabel(ServiceCall call, CreateLabelRequest request) =>
      _handle(request, Label(id: 3, name: request.name));

  @override
  Future<Label> renameLabel(ServiceCall call, RenameLabelRequest request) =>
      _handle(request, Label(id: request.id, name: request.name));

  @override
  Future<Empty> deleteLabel(ServiceCall call, DeleteLabelRequest request) =>
      _handle(request, Empty());

  @override
  Future<ListEffortsResponse> listEfforts(
    ServiceCall call,
    ListEffortsRequest request,
  ) => _handle(
    request,
    ListEffortsResponse(
      efforts: [
        Effort(id: 1, name: 'small'),
        Effort(id: 2, name: 'large'),
      ],
    ),
  );

  @override
  Future<Effort> createEffort(ServiceCall call, CreateEffortRequest request) =>
      _handle(request, Effort(id: 3, name: request.name));

  @override
  Future<Effort> renameEffort(ServiceCall call, RenameEffortRequest request) =>
      _handle(request, Effort(id: request.id, name: request.name));

  @override
  Future<Empty> deleteEffort(ServiceCall call, DeleteEffortRequest request) =>
      _handle(request, Empty());

  @override
  Future<ListBlockersResponse> listBlockers(
    ServiceCall call,
    ListBlockersRequest request,
  ) => _handle(request, ListBlockersResponse());

  @override
  Future<Blocker> createBlocker(
    ServiceCall call,
    CreateBlockerRequest request,
  ) => _handle(request, Blocker(id: 5, description: request.description));

  @override
  Future<Blocker> updateBlocker(
    ServiceCall call,
    UpdateBlockerRequest request,
  ) => _handle(request, Blocker(id: request.id));

  @override
  Future<Empty> deleteBlocker(ServiceCall call, DeleteBlockerRequest request) =>
      _handle(request, Empty());

  @override
  Future<ListCommentsResponse> listComments(
    ServiceCall call,
    ListCommentsRequest request,
  ) => _handle(
    request,
    ListCommentsResponse(
      comments: [
        Comment(id: 1, body: 'first'),
        Comment(id: 2, body: 'second'),
      ],
    ),
  );

  @override
  Future<Comment> createComment(
    ServiceCall call,
    CreateCommentRequest request,
  ) => _handle(request, Comment(id: 7, body: request.body));

  @override
  Future<Comment> updateComment(
    ServiceCall call,
    UpdateCommentRequest request,
  ) => _handle(request, Comment(id: request.id, body: request.body));

  @override
  Future<Empty> deleteComment(ServiceCall call, DeleteCommentRequest request) =>
      _handle(request, Empty());
}

/// Matches an [ItemException] that wraps a [GrpcError] with [code] and whose
/// message carries the server's [message].
Matcher _throwsGrpcItemException(int code, String message) => throwsA(
  isA<ItemException>()
      .having((e) => e.message, 'message', 'gRPC error: $message')
      .having((e) => e.grpcError?.code, 'grpcError.code', code),
);

void main() {
  group('ItemService', () {
    group('constructor', () {
      test('creates service with default values', () {
        final service = ItemService();

        expect(service.host, equals('localhost'));
        expect(service.port, equals(8080));
      });

      test('creates service with custom host', () {
        final service = ItemService(host: 'todo.example.com');

        expect(service.host, equals('todo.example.com'));
        expect(service.port, equals(8080));
      });

      test('creates service with custom port', () {
        final service = ItemService(port: 9090);

        expect(service.host, equals('localhost'));
        expect(service.port, equals(9090));
      });
    });

    group('fromSettings', () {
      test('uses the default backend when nothing is saved', () async {
        setUpInMemoryPrefs();

        final service = await ItemService.fromSettings();

        expect(service.host, equals('localhost'));
        expect(service.port, equals(8080));
        expect(service.requireSecureConnection(), isFalse);
      });

      test('uses the backend saved on the settings page', () async {
        setUpInMemoryPrefs({'backend_url': 'https://todo.example.com:8443'});

        final service = await ItemService.fromSettings();

        expect(service.host, equals('todo.example.com'));
        expect(service.port, equals(8443));
        expect(service.requireSecureConnection(), isTrue);
      });
    });

    group('requireSecureConnection', () {
      test('returns false for localhost', () {
        final service = ItemService(host: 'localhost');
        expect(service.requireSecureConnection(), isFalse);
      });

      test('returns false for 127.0.0.1', () {
        final service = ItemService(host: '127.0.0.1');
        expect(service.requireSecureConnection(), isFalse);
      });

      test('returns false for ::1', () {
        final service = ItemService(host: '::1');
        expect(service.requireSecureConnection(), isFalse);
      });

      test('returns false for empty host', () {
        final service = ItemService(host: '');
        expect(service.requireSecureConnection(), isFalse);
      });

      test('returns true for remote host', () {
        final service = ItemService(host: 'todo.example.com');
        expect(service.requireSecureConnection(), isTrue);
      });
    });

    group('against a gRPC server', () {
      late _FakeItemServer fake;
      late Server server;
      late ItemService service;

      setUpAll(() async {
        fake = _FakeItemServer();
        server = Server.create(services: [fake]);
        await server.serve(address: InternetAddress.loopbackIPv4, port: 0);
      });

      tearDownAll(() async {
        await server.shutdown();
      });

      setUp(() {
        fake.requests.clear();
        fake.error = null;
        service = ItemService(host: '127.0.0.1', port: server.port!);
      });

      tearDown(() async {
        await service.dispose();
      });

      group('listItems', () {
        test('splits the response into active and completed', () async {
          final result = await service.listItems();

          expect(result.active.map((i) => i.title), equals(['active']));
          expect(result.completed.map((i) => i.title), equals(['done']));
          final request = fake.last<ListItemsRequest>();
          expect(request.labels, isEmpty);
          expect(request.hasView(), isFalse);
        });

        test('sends labels and view when given', () async {
          await service.listItems(
            labels: ['home', 'work'],
            view: ItemView.ITEM_VIEW_TRIAGED,
          );

          final request = fake.last<ListItemsRequest>();
          expect(request.labels, equals(['home', 'work']));
          expect(request.view, equals(ItemView.ITEM_VIEW_TRIAGED));
        });

        test('leaves labels out when the list is empty', () async {
          await service.listItems(labels: []);

          expect(fake.last<ListItemsRequest>().labels, isEmpty);
        });
      });

      group('createItem', () {
        test('sends title and description only by default', () async {
          final item = await service.createItem(
            title: 'Buy milk',
            description: '2 litres',
          );

          expect(item.title, equals('Buy milk'));
          final request = fake.last<CreateItemRequest>();
          expect(request.title, equals('Buy milk'));
          expect(request.description, equals('2 litres'));
          expect(request.labels, isEmpty);
          expect(request.hasEffort(), isFalse);
        });

        test('sends labels and effort when given', () async {
          await service.createItem(
            title: 'Buy milk',
            labels: ['home'],
            effort: 'small',
          );

          final request = fake.last<CreateItemRequest>();
          expect(request.labels, equals(['home']));
          expect(request.effort, equals('small'));
        });

        test('leaves out empty labels and effort', () async {
          await service.createItem(title: 'Buy milk', labels: [], effort: '');

          final request = fake.last<CreateItemRequest>();
          expect(request.labels, isEmpty);
          expect(request.hasEffort(), isFalse);
        });
      });

      test('setItemDone sends id and done', () async {
        final item = await service.setItemDone(4, true);

        expect(item.done, isTrue);
        final request = fake.last<SetItemDoneRequest>();
        expect(request.id, equals(4));
        expect(request.done, isTrue);
      });

      test('getItem fetches the item by id', () async {
        final item = await service.getItem(9);

        expect(item.title, equals('item 9'));
        expect(fake.last<GetItemRequest>().id, equals(9));
      });

      test('deleteItem sends the id', () async {
        await service.deleteItem(3);

        expect(fake.last<DeleteItemRequest>().id, equals(3));
      });

      test('updateItem sends id, title and description', () async {
        final item = await service.updateItem(
          id: 2,
          title: 'New title',
          description: 'New description',
        );

        expect(item.title, equals('New title'));
        final request = fake.last<UpdateItemRequest>();
        expect(request.id, equals(2));
        expect(request.title, equals('New title'));
        expect(request.description, equals('New description'));
      });

      group('moveItem', () {
        test('sends only the id by default', () async {
          await service.moveItem(id: 1);

          final request = fake.last<MoveItemRequest>();
          expect(request.id, equals(1));
          expect(request.hasBeforeId(), isFalse);
          expect(request.hasAfterId(), isFalse);
          expect(request.top, isFalse);
          expect(request.bottom, isFalse);
          expect(request.changeList, isFalse);
          expect(request.hasListId(), isFalse);
        });

        // The anchors are a oneof, so each call sends a single one.
        test('sends beforeId', () async {
          await service.moveItem(id: 1, beforeId: 2);

          expect(fake.last<MoveItemRequest>().beforeId, equals(2));
        });

        test('sends afterId', () async {
          await service.moveItem(id: 1, afterId: 3);

          expect(fake.last<MoveItemRequest>().afterId, equals(3));
        });

        test('sends top', () async {
          await service.moveItem(id: 1, top: true);

          expect(fake.last<MoveItemRequest>().top, isTrue);
        });

        test('sends bottom', () async {
          await service.moveItem(id: 1, bottom: true);

          expect(fake.last<MoveItemRequest>().bottom, isTrue);
        });

        test('sends the list only when changing it', () async {
          await service.moveItem(id: 1, listId: 5);
          expect(fake.last<MoveItemRequest>().hasListId(), isFalse);

          await service.moveItem(id: 1, changeList: true, listId: 5);
          final request = fake.last<MoveItemRequest>();
          expect(request.changeList, isTrue);
          expect(request.listId, equals(5));
        });
      });

      group('updateItemLabels', () {
        test('sends labels to add and remove', () async {
          await service.updateItemLabels(
            id: 1,
            add: ['home'],
            remove: ['work'],
          );

          final request = fake.last<UpdateItemLabelsRequest>();
          expect(request.id, equals(1));
          expect(request.add, equals(['home']));
          expect(request.remove, equals(['work']));
        });

        test('sends empty lists when none are given', () async {
          await service.updateItemLabels(id: 1);

          final request = fake.last<UpdateItemLabelsRequest>();
          expect(request.add, isEmpty);
          expect(request.remove, isEmpty);
        });
      });

      group('updateItemLinks', () {
        test('sends ids to add and remove', () async {
          await service.updateItemLinks(id: 1, add: [2, 3], remove: [4]);

          final request = fake.last<UpdateItemLinksRequest>();
          expect(request.id, equals(1));
          expect(request.add, equals([2, 3]));
          expect(request.remove, equals([4]));
        });

        test('sends empty lists when none are given', () async {
          await service.updateItemLinks(id: 1);

          final request = fake.last<UpdateItemLinksRequest>();
          expect(request.add, isEmpty);
          expect(request.remove, isEmpty);
        });
      });

      test('createBlocker sends item id and description', () async {
        final blocker = await service.createBlocker(
          itemId: 1,
          description: 'waiting on Bob',
        );

        expect(blocker.description, equals('waiting on Bob'));
        final request = fake.last<CreateBlockerRequest>();
        expect(request.itemId, equals(1));
        expect(request.description, equals('waiting on Bob'));
      });

      test('deleteBlocker sends the id', () async {
        await service.deleteBlocker(id: 6);

        expect(fake.last<DeleteBlockerRequest>().id, equals(6));
      });

      test('setEffort sends id and effort name', () async {
        await service.setEffort(id: 1, effort: 'large');

        final request = fake.last<SetItemEffortRequest>();
        expect(request.id, equals(1));
        expect(request.effort, equals('large'));
      });

      group('updateItemDueDate', () {
        test('sends the due date as a timestamp', () async {
          final due = DateTime.utc(2026, 3, 1);
          await service.updateItemDueDate(id: 1, dueDate: due);

          final request = fake.last<UpdateItemDueDateRequest>();
          expect(request.id, equals(1));
          expect(request.dueDate, equals(Timestamp.fromDateTime(due)));
        });

        test('clears the due date when none is given', () async {
          await service.updateItemDueDate(id: 1);

          expect(fake.last<UpdateItemDueDateRequest>().hasDueDate(), isFalse);
        });
      });

      group('updateItemCalendarEvent', () {
        test('sends the url', () async {
          const url = 'https://calendar.google.com/calendar/event?eid=abc';
          final item = await service.updateItemCalendarEvent(id: 1, url: url);

          expect(item.calendarEventUrl, equals(url));
          expect(
            fake.last<UpdateItemCalendarEventRequest>().calendarEventUrl,
            equals(url),
          );
        });

        test('sends an empty url by default', () async {
          await service.updateItemCalendarEvent(id: 1);

          expect(
            fake.last<UpdateItemCalendarEventRequest>().calendarEventUrl,
            isEmpty,
          );
        });
      });

      group('updateItemGithubIssue', () {
        test('sends the url', () async {
          const url = 'https://github.com/alexhokl/todo-cli/issues/12';
          final item = await service.updateItemGithubIssue(id: 1, url: url);

          expect(item.githubIssueUrl, equals(url));
          expect(
            fake.last<UpdateItemGithubIssueRequest>().githubIssueUrl,
            equals(url),
          );
        });

        test('sends an empty url by default', () async {
          await service.updateItemGithubIssue(id: 1);

          expect(
            fake.last<UpdateItemGithubIssueRequest>().githubIssueUrl,
            isEmpty,
          );
        });
      });

      test('listLabels returns the labels', () async {
        final labels = await service.listLabels();

        expect(labels.map((l) => l.name), equals(['home', 'work']));
        expect(fake.last<GeneratedMessage>(), isA<ListLabelsRequest>());
      });

      group('createLabel', () {
        test('leaves the colour out when none is given', () async {
          final label = await service.createLabel('urgent');

          expect(label.name, equals('urgent'));
          final request = fake.last<CreateLabelRequest>();
          expect(request.name, equals('urgent'));
          expect(request.hasColour(), isFalse);
        });

        test('sends the canonical colour', () async {
          await service.createLabel('urgent', colour: '#ff0000');

          expect(fake.last<CreateLabelRequest>().colour, equals('#FF0000'));
        });

        test('rejects an invalid colour without calling the server', () {
          expect(
            () => service.createLabel('urgent', colour: 'red'),
            throwsA(isA<ItemException>()),
          );
          expect(fake.requests, isEmpty);
        });
      });

      group('renameLabel', () {
        test('sends name and canonical colour', () async {
          await service.renameLabel(2, name: 'office', colour: '#00ff00');

          final request = fake.last<RenameLabelRequest>();
          expect(request.id, equals(2));
          expect(request.name, equals('office'));
          expect(request.colour, equals('#00FF00'));
        });

        test('leaves name and colour out when not given', () async {
          await service.renameLabel(2);

          final request = fake.last<RenameLabelRequest>();
          expect(request.hasName(), isFalse);
          expect(request.hasColour(), isFalse);
        });
      });

      test('deleteLabel sends the id', () async {
        await service.deleteLabel(2);

        expect(fake.last<DeleteLabelRequest>().id, equals(2));
      });

      test('listEfforts returns the efforts', () async {
        final efforts = await service.listEfforts();

        expect(efforts.map((e) => e.name), equals(['small', 'large']));
      });

      test('createEffort sends the name', () async {
        final effort = await service.createEffort('medium');

        expect(effort.name, equals('medium'));
        expect(fake.last<CreateEffortRequest>().name, equals('medium'));
      });

      test('renameEffort sends id and name', () async {
        final effort = await service.renameEffort(1, name: 'tiny');

        expect(effort.name, equals('tiny'));
        final request = fake.last<RenameEffortRequest>();
        expect(request.id, equals(1));
        expect(request.name, equals('tiny'));
      });

      test('deleteEffort sends the id', () async {
        await service.deleteEffort(1);

        expect(fake.last<DeleteEffortRequest>().id, equals(1));
      });

      test('listComments returns the comments of the item', () async {
        final comments = await service.listComments(8);

        expect(comments.map((c) => c.body), equals(['first', 'second']));
        expect(fake.last<ListCommentsRequest>().itemId, equals(8));
      });

      test('createComment sends item id and body', () async {
        final comment = await service.createComment(itemId: 8, body: 'hello');

        expect(comment.body, equals('hello'));
        final request = fake.last<CreateCommentRequest>();
        expect(request.itemId, equals(8));
        expect(request.body, equals('hello'));
      });

      test('updateComment sends id and body', () async {
        final comment = await service.updateComment(id: 1, body: 'edited');

        expect(comment.body, equals('edited'));
        final request = fake.last<UpdateCommentRequest>();
        expect(request.id, equals(1));
        expect(request.body, equals('edited'));
      });

      test('deleteComment sends the id', () async {
        await service.deleteComment(1);

        expect(fake.last<DeleteCommentRequest>().id, equals(1));
      });

      test('reconnects after dispose', () async {
        await service.getItem(1);
        await service.dispose();

        final item = await service.getItem(2);

        expect(item.id, equals(2));
      });

      group('wraps server errors in ItemException', () {
        // Each entry calls one method; the server fails every call.
        final calls = <String, Future<Object?> Function(ItemService)>{
          'listItems': (s) => s.listItems(),
          'createItem': (s) => s.createItem(title: 't'),
          'setItemDone': (s) => s.setItemDone(1, true),
          'getItem': (s) => s.getItem(1),
          'deleteItem': (s) => s.deleteItem(1),
          'updateItem': (s) => s.updateItem(id: 1, title: 't', description: ''),
          'moveItem': (s) => s.moveItem(id: 1, top: true),
          'updateItemLabels': (s) => s.updateItemLabels(id: 1),
          'updateItemLinks': (s) => s.updateItemLinks(id: 1),
          'createBlocker': (s) => s.createBlocker(itemId: 1, description: 'd'),
          'deleteBlocker': (s) => s.deleteBlocker(id: 1),
          'setEffort': (s) => s.setEffort(id: 1, effort: ''),
          'updateItemDueDate': (s) => s.updateItemDueDate(id: 1),
          'updateItemCalendarEvent': (s) => s.updateItemCalendarEvent(id: 1),
          'updateItemGithubIssue': (s) => s.updateItemGithubIssue(id: 1),
          'listLabels': (s) => s.listLabels(),
          'createLabel': (s) => s.createLabel('l'),
          'renameLabel': (s) => s.renameLabel(1, name: 'l'),
          'deleteLabel': (s) => s.deleteLabel(1),
          'listEfforts': (s) => s.listEfforts(),
          'createEffort': (s) => s.createEffort('e'),
          'renameEffort': (s) => s.renameEffort(1, name: 'e'),
          'deleteEffort': (s) => s.deleteEffort(1),
          'listComments': (s) => s.listComments(1),
          'createComment': (s) => s.createComment(itemId: 1, body: 'b'),
          'updateComment': (s) => s.updateComment(id: 1, body: 'b'),
          'deleteComment': (s) => s.deleteComment(1),
        };

        for (final entry in calls.entries) {
          test(entry.key, () async {
            fake.error = const GrpcError.notFound('item not found');

            await expectLater(
              entry.value(service),
              _throwsGrpcItemException(StatusCode.notFound, 'item not found'),
            );
          });
        }
      });
    });
  });

  group('ItemException', () {
    test('stores message', () {
      final exception = ItemException('something failed');
      expect(exception.message, equals('something failed'));
      expect(exception.grpcError, isNull);
    });

    test('toString includes message', () {
      final exception = ItemException('something failed');
      expect(exception.toString(), equals('ItemException: something failed'));
    });
  });

  group('normaliseColour', () {
    test('returns null for null input', () {
      expect(ItemService.normaliseColour(null), isNull);
    });

    test('returns null for empty string', () {
      expect(ItemService.normaliseColour(''), isNull);
    });

    test('returns canonical upper-case for valid upper-case input', () {
      expect(ItemService.normaliseColour('#FF0000'), equals('#FF0000'));
    });

    test('canonicalises lower-case hex to upper-case', () {
      expect(ItemService.normaliseColour('#00ff00'), equals('#00FF00'));
    });

    test('canonicalises mixed-case hex to upper-case', () {
      expect(ItemService.normaliseColour('#aBcDeF'), equals('#ABCDEF'));
    });

    test('throws when hash prefix is missing', () {
      expect(
        () => ItemService.normaliseColour('FF0000'),
        throwsA(isA<ItemException>()),
      );
    });

    test('throws when too short', () {
      expect(
        () => ItemService.normaliseColour('#FF0'),
        throwsA(isA<ItemException>()),
      );
    });

    test('throws when too long', () {
      expect(
        () => ItemService.normaliseColour('#FF00000'),
        throwsA(isA<ItemException>()),
      );
    });

    test('throws on non-hex characters', () {
      expect(
        () => ItemService.normaliseColour('#GGGGGG'),
        throwsA(isA<ItemException>()),
      );
    });
  });
}
