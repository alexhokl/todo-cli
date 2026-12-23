import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo/proto/item.pb.dart';
import 'package:todo/services/item_service.dart';
import 'package:todo/services/wear_protocol.dart';

/// Phone side of the Wear OS app. The Kotlin `TodoRelayService` and
/// `PendingSyncWorker` start a headless engine on `wearRelayMain` (in
/// main.dart) and call this over the `com.alexhokl.todo/relay` channel, so
/// the watch reaches the server through the phone's Tailscale connection.
class WearRelay {
  WearRelay({
    Future<ItemService> Function()? serviceFactory,
    SharedPreferencesAsync? prefs,
    DateTime Function()? clock,
  }) : _serviceFactory = serviceFactory ?? ItemService.fromSettings,
       _prefs = prefs ?? SharedPreferencesAsync(),
       _clock = clock ?? DateTime.now;

  /// Preferences key of the UUIDs already created, as a JSON map of UUID to
  /// creation time (epoch ms).
  static const String createdUuidsKey = 'wear_created_uuids';

  /// How long a created UUID is remembered. A data item is only delivered
  /// again if the phone dies between creating the item and deleting the data
  /// item, so this is far longer than needed.
  static const Duration rememberCreatedFor = Duration(days: 30);

  final Future<ItemService> Function() _serviceFactory;
  final SharedPreferencesAsync _prefs;
  final DateTime Function() _clock;

  /// Answers the watch's list request with the items of the view it asks for
  /// (triaged or untriaged), trimmed to id and title. Any other view, or none
  /// (as from a build before the untriaged view), is listed as triaged.
  Future<Uint8List> handleList(Uint8List request) async {
    final view = ListItemsRequest.fromBuffer(request).view;
    final service = await _serviceFactory();
    final result = await service.listItems(
      view: isWatchView(view) ? view : ItemView.ITEM_VIEW_TRIAGED,
    );
    return trimForWatch(result.active).writeToBuffer();
  }

  /// Creates the item queued on the watch under [uuid], unless that UUID was
  /// already created. Throws when the server call fails, so the caller keeps
  /// the data item and retries.
  Future<void> handleCreate(String uuid, Uint8List request) async {
    final now = _clock();
    final created = await _loadCreated(now);
    if (!created.containsKey(uuid)) {
      final title = CreateItemRequest.fromBuffer(request).title.trim();
      // An empty title would be rejected on every retry; drop it instead.
      if (title.isNotEmpty) {
        final service = await _serviceFactory();
        await service.createItem(title: title);
      }
      created[uuid] = now.millisecondsSinceEpoch;
    }
    await _prefs.setString(createdUuidsKey, jsonEncode(created));
  }

  /// The remembered UUIDs, without those older than [rememberCreatedFor].
  Future<Map<String, int>> _loadCreated(DateTime now) async {
    final raw = await _prefs.getString(createdUuidsKey);
    if (raw == null) return {};
    final cutoff = now.subtract(rememberCreatedFor).millisecondsSinceEpoch;
    final decoded = (jsonDecode(raw) as Map<String, dynamic>)
        .cast<String, int>();
    return {
      for (final entry in decoded.entries)
        if (entry.value >= cutoff) entry.key: entry.value,
    };
  }
}

/// Name of the channel between the Kotlin relay and [WearRelay].
const String wearRelayChannelName = 'com.alexhokl.todo/relay';

/// Body of the headless entrypoint `wearRelayMain`: serves `list` and
/// `create` calls, then tells Kotlin it is ready (calls sent earlier would
/// be dropped).
Future<void> runWearRelay({WearRelay? relay}) async {
  final handler = relay ?? WearRelay();
  const channel = MethodChannel(wearRelayChannelName);
  channel.setMethodCallHandler((call) async {
    switch (call.method) {
      case 'list':
        return handler.handleList(call.arguments as Uint8List);
      case 'create':
        final args = call.arguments as Map<Object?, Object?>;
        await handler.handleCreate(
          args['uuid']! as String,
          args['request']! as Uint8List,
        );
        return null;
      default:
        throw MissingPluginException('${call.method} is not implemented');
    }
  });
  await channel.invokeMethod<void>('ready');
}
