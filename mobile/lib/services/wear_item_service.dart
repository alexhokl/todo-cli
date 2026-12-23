import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_helper/grpc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo/proto/item.pb.dart';
import 'package:todo/services/wear_protocol.dart';
import 'package:uuid/uuid.dart';

const MethodChannel _wearChannel = MethodChannel('com.alexhokl.todo/wear');
const EventChannel _rotaryChannel = EventChannel('com.alexhokl.todo/rotary');

/// Whether the app runs on a Wear OS watch. The same APK runs on the phone
/// and the watch; main.dart picks the UI with this.
Future<bool> isWatch() async {
  if (kIsWeb || !Platform.isAndroid) return false;
  try {
    return await _wearChannel.invokeMethod<bool>('isWatch') ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}

/// Scroll deltas (logical pixels, positive scrolls down) from the watch's
/// rotary crown.
Stream<double> rotaryScrollDeltas() =>
    _rotaryChannel.receiveBroadcastStream().map((delta) => delta as double);

/// Error codes of the `com.alexhokl.todo/wear` channel.
abstract final class WearErrorCode {
  /// No phone running the relay answers.
  static const String phoneUnreachable = 'phone_unreachable';
}

/// A failure to reach the server through the phone. [code] tells the UI
/// whether the phone itself was unreachable.
class WearException extends ServiceException {
  WearException(this.code, super.message);

  final String code;

  bool get phoneUnreachable => code == WearErrorCode.phoneUnreachable;

  @override
  String toString() => 'WearException($code): $message';
}

/// The watch's item list: fresh from the phone, or the last one received
/// when the phone could not answer ([error] then says why).
class WatchItems {
  WatchItems({required this.items, required this.fetchedAt, this.error});

  /// Triaged items in manual order, carrying only id and title.
  final List<Item> items;

  /// When the phone returned [items].
  final DateTime fetchedAt;

  /// Set when [items] comes from the cache because the refresh failed.
  final WearException? error;

  bool get fromCache => error != null;
}

/// An item queued on the watch that the phone has not created yet.
class PendingCreate {
  PendingCreate({
    required this.uuid,
    required this.title,
    required this.queuedAt,
  });

  final String uuid;
  final String title;
  final DateTime queuedAt;
}

/// Watch side of the Wear OS app. Lists items through the paired phone and
/// queues new ones as Data Layer data items, which the phone creates once it
/// is reachable. Widgets take this as a parameter so tests can pass a fake.
class WearItemService {
  WearItemService({
    this._channel = _wearChannel,
    SharedPreferencesAsync? prefs,
    DateTime Function()? clock,
    String Function()? newUuid,
  }) : _prefs = prefs ?? SharedPreferencesAsync(),
       _clock = clock ?? DateTime.now,
       _newUuid = newUuid ?? const Uuid().v4;

  /// Preferences key of the last list of [view] received from the phone;
  /// each view has its own, so the cached fallback shows the right list.
  static String cacheKey(ItemView view) =>
      'wear_items_cache_${view == ItemView.ITEM_VIEW_UNTRIAGED ? 'untriaged' : 'triaged'}';

  /// Preferences key of the view shown last, as [ItemView.value].
  static const String viewKey = 'wear_view';

  final MethodChannel _channel;
  final SharedPreferencesAsync _prefs;
  final DateTime Function() _clock;
  final String Function() _newUuid;

  /// Fetches the items of [view] (triaged or untriaged) through the phone.
  /// When that fails, returns the last list of [view] received with
  /// [WatchItems.error] set, or throws a [WearException] when there is none.
  Future<WatchItems> listItems(ItemView view) async {
    try {
      final reply = await _channel.invokeMethod<Uint8List>(
        'listItems',
        watchListRequest(view).writeToBuffer(),
      );
      final items = ListItemsResponse.fromBuffer(reply!).active.toList();
      final result = WatchItems(items: items, fetchedAt: _clock());
      await _saveCache(view, result);
      return result;
    } on PlatformException catch (e) {
      final error = WearException(e.code, e.message ?? e.code);
      final cached = await _loadCache(view);
      if (cached == null) throw error;
      return WatchItems(
        items: cached.items,
        fetchedAt: cached.fetchedAt,
        error: error,
      );
    }
  }

  /// Queues a new item with [title]. It is stored on the watch at once and
  /// created by the phone whenever it is reachable.
  Future<void> createItem(String title) async {
    try {
      await _channel.invokeMethod<void>('queueCreate', {
        'uuid': _newUuid(),
        'request': watchCreateRequest(title).writeToBuffer(),
      });
    } on PlatformException catch (e) {
      throw WearException(e.code, e.message ?? e.code);
    }
  }

  /// Items queued on the watch and not created yet, oldest first.
  Future<List<PendingCreate>> pendingCreates() async {
    final List<Object?> raw;
    try {
      raw = await _channel.invokeListMethod<Object?>('pendingCreates') ?? [];
    } on PlatformException catch (e) {
      throw WearException(e.code, e.message ?? e.code);
    }
    final pending = [
      for (final entry in raw.cast<Map<Object?, Object?>>())
        PendingCreate(
          uuid: entry['uuid']! as String,
          title: CreateItemRequest.fromBuffer(
            entry['request']! as Uint8List,
          ).title,
          queuedAt: DateTime.fromMillisecondsSinceEpoch(
            entry['queuedAt']! as int,
          ),
        ),
    ];
    pending.sort((a, b) => a.queuedAt.compareTo(b.queuedAt));
    return pending;
  }

  /// The view shown last; triaged the first time.
  Future<ItemView> loadView() async {
    final view = ItemView.valueOf(await _prefs.getInt(viewKey) ?? -1);
    return view != null && isWatchView(view)
        ? view
        : ItemView.ITEM_VIEW_TRIAGED;
  }

  /// Remembers [view] as the one to open on next time.
  Future<void> saveView(ItemView view) => _prefs.setInt(viewKey, view.value);

  Future<void> _saveCache(ItemView view, WatchItems result) => _prefs.setString(
    cacheKey(view),
    jsonEncode({
      'fetchedAt': result.fetchedAt.millisecondsSinceEpoch,
      'items': [
        for (final item in result.items) {'id': item.id, 'title': item.title},
      ],
    }),
  );

  Future<WatchItems?> _loadCache(ItemView view) async {
    final raw = await _prefs.getString(cacheKey(view));
    if (raw == null) return null;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return WatchItems(
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(json['fetchedAt'] as int),
      items: [
        for (final item in (json['items'] as List).cast<Map<String, dynamic>>())
          Item(id: item['id'] as int, title: item['title'] as String),
      ],
    );
  }
}
