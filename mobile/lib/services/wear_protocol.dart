/// Messages exchanged between the watch and the phone over the Wearable Data
/// Layer. They are the server's own protobuf messages, so no new format is
/// introduced: the watch sends a [ListItemsRequest] or a [CreateItemRequest]
/// and the phone passes it on to the server.
library;

import 'package:todo/proto/item.pb.dart';

/// The request the watch sends for its list: triaged items only, since with
/// no view the server returns the active and completed buckets.
ListItemsRequest watchListRequest() =>
    ListItemsRequest(view: ItemView.ITEM_VIEW_TRIAGED);

/// The request the watch queues for a new item; only a title is supported.
CreateItemRequest watchCreateRequest(String title) =>
    CreateItemRequest(title: title.trim());

/// The phone's reply to a list request. Data Layer messages are limited to
/// about 100 KB, so each item keeps only its id and title.
ListItemsResponse trimForWatch(Iterable<Item> active) => ListItemsResponse(
  active: active.map((item) => Item(id: item.id, title: item.title)),
);
