import 'package:dropline/order.dart';
import 'package:flutter_test/flutter_test.dart';

DeliveryOrder make({OrderStatus status = OrderStatus.placed, String? courier}) => DeliveryOrder(
      id: 'D-1',
      customer: 'Mona Adel',
      address: '12 Corniche St',
      total: 180,
      status: status,
      courier: courier,
    );

void main() {
  test('advances through the flow', () {
    var o = make();
    o = o.advance();
    expect(o.status, OrderStatus.preparing);
    o = o.advance(courierName: 'Omar');
    expect(o.status, OrderStatus.onTheWay);
    expect(o.courier, 'Omar');
    expect(o.etaMinutes, 25);
    o = o.advance();
    expect(o.status, OrderStatus.delivered);
    expect(o.etaMinutes, isNull);
    expect(o.isOpen, isFalse);
    expect(o.next, isNull);
  });

  test('cannot go on the way without a courier', () {
    expect(() => make(status: OrderStatus.preparing).advance(), throwsArgumentError);
    expect(() => make(status: OrderStatus.preparing, courier: '  ').advance(), throwsArgumentError);
  });

  test('keeps an assigned courier', () {
    final o = make(status: OrderStatus.preparing, courier: 'Salma').advance();
    expect(o.courier, 'Salma');
  });

  test('finished orders cannot change', () {
    expect(() => make(status: OrderStatus.delivered).advance(), throwsStateError);
    expect(() => make(status: OrderStatus.cancelled).cancel(), throwsStateError);
  });

  test('cancel clears the eta', () {
    final o = make(status: OrderStatus.onTheWay, courier: 'Omar').copyWith(etaMinutes: 10).cancel();
    expect(o.status, OrderStatus.cancelled);
    expect(o.etaMinutes, isNull);
  });

  test('filters by status and text', () {
    final orders = [
      make(),
      make(status: OrderStatus.delivered).copyWith(),
      DeliveryOrder(id: 'D-2', customer: 'Karim', address: 'Smouha', total: 90),
    ];
    expect(filterOrders(orders, status: OrderStatus.placed).length, 2);
    expect(filterOrders(orders, query: 'smouha').single.id, 'D-2');
    expect(filterOrders(orders, query: 'mona', status: OrderStatus.delivered).length, 1);
    expect(filterOrders(orders, query: 'zzz'), isEmpty);
  });

  test('counts by status', () {
    final c = countByStatus([make(), make(), make(status: OrderStatus.delivered)]);
    expect(c[OrderStatus.placed], 2);
    expect(c[OrderStatus.delivered], 1);
    expect(c[OrderStatus.cancelled], 0);
  });
}
