/// Messages exchanged between the watch and the phone over the Wearable Data
/// Layer. They are the server's own protobuf messages, so no new format is
/// introduced: the watch sends a [ListItemsRequest] or a [CreateItemRequest]
/// and the phone passes it on to the server.
library;

import 'package:todo/proto/item.pb.dart';

/// The views the watch can show, in the order its toggle cycles through.
const List<ItemView> watchViews = [
  ItemView.ITEM_VIEW_TRIAGED,
  ItemView.ITEM_VIEW_UNTRIAGED,
];

/// Whether the watch can show [view]; anything else is listed as triaged.
bool isWatchView(ItemView view) => watchViews.contains(view);

/// The request the watch sends for the list of [view]. A view is always set,
/// since with none the server returns the active and completed buckets.
ListItemsRequest watchListRequest(ItemView view) => ListItemsRequest(
  view: isWatchView(view) ? view : ItemView.ITEM_VIEW_TRIAGED,
);

/// The request the watch queues for a new item; only a title is supported.
CreateItemRequest watchCreateRequest(String title) =>
    CreateItemRequest(title: title.trim());

/// The phone's reply to a list request. Data Layer messages are limited to
/// about 100 KB, so each item keeps only its id and title.
ListItemsResponse trimForWatch(Iterable<Item> active) => ListItemsResponse(
  active: active.map((item) => Item(id: item.id, title: item.title)),
);
