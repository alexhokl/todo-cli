import 'package:flutter_test/flutter_test.dart';
import 'package:todo/proto/item.pb.dart';
import 'package:todo/services/wear_protocol.dart';

void main() {
  test('watchListRequest carries a watch view, triaged otherwise', () {
    expect(
      watchListRequest(ItemView.ITEM_VIEW_TRIAGED).view,
      ItemView.ITEM_VIEW_TRIAGED,
    );
    expect(
      watchListRequest(ItemView.ITEM_VIEW_UNTRIAGED).view,
      ItemView.ITEM_VIEW_UNTRIAGED,
    );
    expect(
      watchListRequest(ItemView.ITEM_VIEW_DONE).view,
      ItemView.ITEM_VIEW_TRIAGED,
    );
  });

  test('watchCreateRequest trims the title and sets nothing else', () {
    final request = watchCreateRequest('  buy milk \n');
    expect(request.title, 'buy milk');
    expect(request.description, isEmpty);
    expect(request.labels, isEmpty);
    expect(request.hasEffort(), isFalse);
  });

  test('trimForWatch keeps only id and title of each item, in order', () {
    final items = [
      Item(
        id: 1,
        title: 'first',
        description: 'a long description',
        priority: 3,
        labels: [Label(id: 9, name: 'work')],
      ),
      Item(id: 2, title: 'second', description: 'more'),
    ];

    final response = trimForWatch(items);

    expect(response.completed, isEmpty);
    expect(response.active.map((i) => i.id), [1, 2]);
    expect(response.active.map((i) => i.title), ['first', 'second']);
    for (final item in response.active) {
      expect(item.description, isEmpty);
      expect(item.hasPriority(), isFalse);
      expect(item.labels, isEmpty);
    }
    // The point of trimming: the reply stays small for the Data Layer.
    expect(
      response.writeToBuffer().length,
      lessThan(ListItemsResponse(active: items).writeToBuffer().length),
    );
  });
}
