import 'package:flutter/services.dart';
import 'package:flutter_helper/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo/proto/item.pb.dart';
import 'package:todo/services/wear_item_service.dart';
import 'package:todo/services/wear_protocol.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('test/wear');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late List<MethodCall> calls;
  late Future<Object?> Function(MethodCall call) answer;
  late DateTime now;
  late WearItemService service;

  setUp(() {
    setUpInMemoryPrefs();
    calls = [];
    answer = (_) async => null;
    now = DateTime(2026, 12, 23, 14, 5);
    messenger.setMockMethodCallHandler(channel, (call) {
      calls.add(call);
      return answer(call);
    });
    service = WearItemService(
      channel: channel,
      prefs: SharedPreferencesAsync(),
      clock: () => now,
      newUuid: () => 'uuid-1',
    );
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Uint8List listReply(List<String> titles) => ListItemsResponse(
    active: [
      for (var i = 0; i < titles.length; i++) Item(id: i + 1, title: titles[i]),
    ],
  ).writeToBuffer();

  group('listItems', () {
    test('sends the triaged list request and returns the reply', () async {
      answer = (_) async => listReply(['one', 'two']);

      final result = await service.listItems();

      expect(calls.single.method, 'listItems');
      expect(
        ListItemsRequest.fromBuffer(calls.single.arguments as Uint8List).view,
        ItemView.ITEM_VIEW_TRIAGED,
      );
      expect(result.items.map((i) => i.title), ['one', 'two']);
      expect(result.fetchedAt, now);
      expect(result.fromCache, isFalse);
    });

    test('falls back to the last list when the phone is unreachable', () async {
      answer = (_) async => listReply(['cached']);
      await service.listItems();
      final fetchedAt = now;

      now = now.add(const Duration(hours: 1));
      answer = (_) async => throw PlatformException(
        code: WearErrorCode.phoneUnreachable,
        message: 'no phone is reachable',
      );
      final result = await service.listItems();

      expect(result.fromCache, isTrue);
      expect(result.error!.phoneUnreachable, isTrue);
      expect(result.items.single.id, 1);
      expect(result.items.single.title, 'cached');
      expect(result.fetchedAt, fetchedAt);
    });

    test('other relay failures also fall back, flagged as such', () async {
      answer = (_) async => listReply(['cached']);
      await service.listItems();

      answer = (_) async =>
          throw PlatformException(code: 'relay_failed', message: 'down');
      final result = await service.listItems();

      expect(result.fromCache, isTrue);
      expect(result.error!.phoneUnreachable, isFalse);
      expect(result.error!.message, 'down');
    });

    test('throws when the phone is unreachable and nothing is cached', () {
      answer = (_) async =>
          throw PlatformException(code: WearErrorCode.phoneUnreachable);

      expect(
        service.listItems(),
        throwsA(
          isA<WearException>().having(
            (e) => e.phoneUnreachable,
            'phoneUnreachable',
            isTrue,
          ),
        ),
      );
    });
  });

  group('createItem', () {
    test('queues the trimmed title under a new UUID', () async {
      await service.createItem('  buy milk ');

      expect(calls.single.method, 'queueCreate');
      final args = calls.single.arguments as Map<Object?, Object?>;
      expect(args['uuid'], 'uuid-1');
      expect(
        CreateItemRequest.fromBuffer(args['request']! as Uint8List).title,
        'buy milk',
      );
    });

    test('reports a failure to queue', () {
      answer = (_) async =>
          throw PlatformException(code: 'queue_failed', message: 'full');

      expect(service.createItem('x'), throwsA(isA<WearException>()));
    });
  });

  group('pendingCreates', () {
    test('decodes titles and sorts oldest first', () async {
      answer = (_) async => [
        {
          'uuid': 'b',
          'request': watchCreateRequest('second').writeToBuffer(),
          'queuedAt': 2000,
        },
        {
          'uuid': 'a',
          'request': watchCreateRequest('first').writeToBuffer(),
          'queuedAt': 1000,
        },
      ];

      final pending = await service.pendingCreates();

      expect(pending.map((p) => p.uuid), ['a', 'b']);
      expect(pending.map((p) => p.title), ['first', 'second']);
      expect(pending.first.queuedAt, DateTime.fromMillisecondsSinceEpoch(1000));
    });

    test('none queued', () async {
      expect(await service.pendingCreates(), isEmpty);
    });

    test('reports a failure to read', () {
      answer = (_) async => throw PlatformException(code: 'pending_failed');

      expect(service.pendingCreates(), throwsA(isA<WearException>()));
    });
  });

  test('isWatch is false off Android (tests run on the host)', () async {
    expect(await isWatch(), isFalse);
  });
}
