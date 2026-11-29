enum OrderStatus { placed, preparing, onTheWay, delivered, cancelled }

extension OrderStatusLabel on OrderStatus {
  String get label => switch (this) {
        OrderStatus.placed => 'Placed',
        OrderStatus.preparing => 'Preparing',
        OrderStatus.onTheWay => 'On the way',
        OrderStatus.delivered => 'Delivered',
        OrderStatus.cancelled => 'Cancelled',
      };
}

/// Steps shown in the timeline, in order.
const timeline = [
  OrderStatus.placed,
  OrderStatus.preparing,
  OrderStatus.onTheWay,
  OrderStatus.delivered,
];

class DeliveryOrder {
  const DeliveryOrder({
    required this.id,
    required this.customer,
    required this.address,
    required this.total,
    this.courier,
    this.status = OrderStatus.placed,
    this.etaMinutes,
  });

  final String id;
  final String customer;
  final String address;
  final double total;
  final String? courier;
  final OrderStatus status;
  final int? etaMinutes;

  bool get isOpen => status != OrderStatus.delivered && status != OrderStatus.cancelled;

  /// Next status in the flow, or null when the order is finished.
  OrderStatus? get next {
    if (!isOpen) return null;
    final i = timeline.indexOf(status);
    return timeline[i + 1];
  }

  DeliveryOrder copyWith({OrderStatus? status, String? courier, int? etaMinutes, bool clearEta = false}) =>
      DeliveryOrder(
        id: id,
        customer: customer,
        address: address,
        total: total,
        courier: courier ?? this.courier,
        status: status ?? this.status,
        etaMinutes: clearEta ? null : (etaMinutes ?? this.etaMinutes),
      );

  /// Move to the next step. Going on the way needs a courier; the ETA is cleared when delivered.
  DeliveryOrder advance({String? courierName}) {
    final n = next;
    if (n == null) throw StateError('Order $id is already ${status.label}');
    final c = courierName ?? courier;
    if (n == OrderStatus.onTheWay && (c == null || c.trim().isEmpty)) {
      throw ArgumentError('Assign a courier before sending order $id out');
    }
    return copyWith(
      status: n,
      courier: c,
      etaMinutes: n == OrderStatus.onTheWay ? 25 : null,
      clearEta: n != OrderStatus.onTheWay,
    );
  }

  DeliveryOrder cancel() {
    if (!isOpen) throw StateError('Order $id is already ${status.label}');
    return copyWith(status: OrderStatus.cancelled, clearEta: true);
  }
}

List<DeliveryOrder> filterOrders(List<DeliveryOrder> orders, {OrderStatus? status, String query = ''}) {
  final q = query.trim().toLowerCase();
  return orders.where((o) {
    final byStatus = status == null || o.status == status;
    final byText = q.isEmpty ||
        o.id.toLowerCase().contains(q) ||
        o.customer.toLowerCase().contains(q) ||
        o.address.toLowerCase().contains(q);
    return byStatus && byText;
  }).toList();
}

Map<OrderStatus, int> countByStatus(List<DeliveryOrder> orders) => {
      for (final s in OrderStatus.values) s: orders.where((o) => o.status == s).length,
    };
