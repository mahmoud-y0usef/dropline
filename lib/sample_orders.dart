import 'order.dart';

List<DeliveryOrder> sampleOrders() => const [
      DeliveryOrder(id: 'D-1042', customer: 'Mona Adel', address: '12 Corniche St, Alexandria', total: 245.5, status: OrderStatus.onTheWay, courier: 'Omar', etaMinutes: 12),
      DeliveryOrder(id: 'D-1043', customer: 'Karim Hassan', address: '5 Smouha Blvd, Alexandria', total: 98, status: OrderStatus.preparing),
      DeliveryOrder(id: 'D-1044', customer: 'Heba Samir', address: '33 Gleem Ave, Alexandria', total: 310, status: OrderStatus.placed),
      DeliveryOrder(id: 'D-1045', customer: 'Tarek Fouad', address: '8 Stanley Rd, Alexandria', total: 150, status: OrderStatus.delivered, courier: 'Salma'),
      DeliveryOrder(id: 'D-1046', customer: 'Dina Ashraf', address: '21 Sporting St, Alexandria', total: 72.25, status: OrderStatus.placed),
      DeliveryOrder(id: 'D-1047', customer: 'Ali Mostafa', address: '90 El Horreya Rd, Alexandria', total: 410, status: OrderStatus.cancelled),
    ];
