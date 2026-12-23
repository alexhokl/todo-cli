import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_helper/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo/proto/item.pb.dart';
import 'package:todo/services/item_service.dart';
import 'package:todo/services/wear_protocol.dart';
import 'package:todo/services/wear_relay.dart';

/// Records the calls the relay makes and scripts the server's answers.
class _FakeItemService extends ItemService {
  _FakeItemService({this.active = const []});

  final List<Item> active;
  final List<ItemView?> viewsCalled = [];
  final List<String> createdTitles = [];

  /// When non-null, [createItem] throws this.
  Object? createError;

  @override
  Future<ListItemsResult> listItems({
    List<String>? labels,
    ItemView? view,
  }) async {
    viewsCalled.add(view);
    return ListItemsResult(active: active, completed: [Item(id: 99)]);
  }

  @override
  Future<Item> createItem({
    required String title,
    String description = '',
    List<String>? labels,
    String? effort,
  }) async {
    if (createError != null) throw createError!;
    createdTitles.add(title);
    return Item(id: createdTitles.length, title: title);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _FakeItemService service;
  late DateTime now;
  late WearRelay relay;

  setUp(() {
    setUpInMemoryPrefs();
    service = _FakeItemService(
      active: [Item(id: 1, title: 'one', description: 'details')],
    );
    now = DateTime(2026, 12, 23, 10);
    relay = WearRelay(
      serviceFactory: () async => service,
      prefs: SharedPreferencesAsync(),
      clock: () => now,
    );
  });

  Future<Map<String, dynamic>> createdUuids() async {
    final raw = await SharedPreferencesAsync().getString(
      WearRelay.createdUuidsKey,
    );
    return raw == null ? {} : jsonDecode(raw) as Map<String, dynamic>;
  }

  Uint8List createRequest(String title) =>
      watchCreateRequest(title).writeToBuffer();

  group('handleList', () {
    test('asks the server for the triaged view and trims the reply', () async {
      final reply = await relay.handleList(
        watchListRequest(ItemView.ITEM_VIEW_TRIAGED).writeToBuffer(),
      );

      expect(service.viewsCalled, [ItemView.ITEM_VIEW_TRIAGED]);
      final response = ListItemsResponse.fromBuffer(reply);
      expect(response.active.single.title, 'one');
      expect(response.active.single.description, isEmpty);
      expect(response.completed, isEmpty);
    });

    test('asks the server for the untriaged view when requested', () async {
      await relay.handleList(
        watchListRequest(ItemView.ITEM_VIEW_UNTRIAGED).writeToBuffer(),
      );

      expect(service.viewsCalled, [ItemView.ITEM_VIEW_UNTRIAGED]);
    });

    test('lists any other view, or none, as triaged', () async {
      // A watch build from before the untriaged view, or a stray request.
      for (final view in [
        ItemView.ITEM_VIEW_UNSPECIFIED,
        ItemView.ITEM_VIEW_DONE,
        ItemView.ITEM_VIEW_TIME_SENSITIVE,
      ]) {
        await relay.handleList(ListItemsRequest(view: view).writeToBuffer());
      }

      expect(service.viewsCalled, List.filled(3, ItemView.ITEM_VIEW_TRIAGED));
    });
  });

  group('handleCreate', () {
    test('creates the item and remembers its UUID', () async {
      await relay.handleCreate('uuid-1', createRequest('buy milk'));

      expect(service.createdTitles, ['buy milk']);
      expect(await createdUuids(), {'uuid-1': now.millisecondsSinceEpoch});
    });

    test('a UUID delivered again is not created twice', () async {
      await relay.handleCreate('uuid-1', createRequest('buy milk'));
      await relay.handleCreate('uuid-1', createRequest('buy milk'));
      await relay.handleCreate('uuid-2', createRequest('buy bread'));

      expect(service.createdTitles, ['buy milk', 'buy bread']);
    });

    test('a failed create is rethrown and not remembered', () async {
      service.createError = ItemException(
        'gRPC error: unavailable',
        grpcError: const GrpcError.unavailable('unavailable'),
      );

      await expectLater(
        relay.handleCreate('uuid-1', createRequest('buy milk')),
        throwsA(isA<ItemException>()),
      );
      expect(await createdUuids(), isEmpty);

      // The retry goes through once the server is back.
      service.createError = null;
      await relay.handleCreate('uuid-1', createRequest('buy milk'));
      expect(service.createdTitles, ['buy milk']);
    });

    test('an empty title is dropped instead of retried forever', () async {
      await relay.handleCreate('uuid-1', createRequest('   '));

      expect(service.createdTitles, isEmpty);
      expect((await createdUuids()).keys, ['uuid-1']);
    });

    test('UUIDs older than 30 days are forgotten', () async {
      await relay.handleCreate('old', createRequest('old item'));
      now = now.add(const Duration(days: 31));
      await relay.handleCreate('new', createRequest('new item'));

      expect((await createdUuids()).keys, ['new']);
    });
  });

  group('runWearRelay', () {
    const channel = MethodChannel(wearRelayChannelName);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('serves list and create, then reports ready', () async {
      final kotlinCalls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        kotlinCalls.add(call.method);
        return null;
      });

      await runWearRelay(relay: relay);
      expect(kotlinCalls, ['ready']);

      Future<ByteData?> send(String method, Object? arguments) =>
          messenger.handlePlatformMessage(
            wearRelayChannelName,
            channel.codec.encodeMethodCall(MethodCall(method, arguments)),
            null,
          );

      Future<Object?> callDart(String method, Object? arguments) async =>
          channel.codec.decodeEnvelope((await send(method, arguments))!);

      final listReply = await callDart(
        'list',
        watchListRequest(ItemView.ITEM_VIEW_TRIAGED).writeToBuffer(),
      );
      expect(
        ListItemsResponse.fromBuffer(listReply! as Uint8List).active.single.id,
        1,
      );

      await callDart('create', {
        'uuid': 'uuid-1',
        'request': createRequest('from the watch'),
      });
      expect(service.createdTitles, ['from the watch']);

      // An empty reply is how Kotlin sees notImplemented().
      expect(await send('unknown', null), isNull);
    });
  });
}
