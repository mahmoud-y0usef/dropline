import 'package:material_ui/material_ui.dart';

import 'order.dart';
import 'sample_orders.dart';

void main() => runApp(const DroplineApp());

class DroplineApp extends StatelessWidget {
  const DroplineApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Dropline',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0E7490)),
          scaffoldBackgroundColor: const Color(0xFFF4F7F9),
        ),
        home: const OrdersPage(),
      );
}

const couriers = ['Omar', 'Salma', 'Youssef', 'Nour'];

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  List<DeliveryOrder> orders = sampleOrders();
  OrderStatus? filter;
  String query = '';

  void _replace(DeliveryOrder updated) =>
      setState(() => orders = [for (final o in orders) o.id == updated.id ? updated : o]);

  Future<void> _advance(DeliveryOrder o) async {
    String? courier;
    if (o.next == OrderStatus.onTheWay && (o.courier == null || o.courier!.isEmpty)) {
      courier = await showDialog<String>(
        context: context,
        builder: (c) => SimpleDialog(
          title: Text('Assign a courier to ${o.id}'),
          children: [
            for (final n in couriers) SimpleDialogOption(onPressed: () => Navigator.pop(c, n), child: Text(n)),
          ],
        ),
      );
      if (courier == null) return;
    }
    _replace(o.advance(courierName: courier));
  }

  @override
  Widget build(BuildContext context) {
    final counts = countByStatus(orders);
    final shown = filterOrders(orders, status: filter, query: query);
    final open = orders.where((o) => o.isOpen).length;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Dropline', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('$open open orders', style: const TextStyle(fontWeight: FontWeight.w600))),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search order, customer or address',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => setState(() => query = v),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text('All (${orders.length})'),
                        selected: filter == null,
                        onSelected: (_) => setState(() => filter = null),
                      ),
                      for (final s in OrderStatus.values)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text('${s.label} (${counts[s]})'),
                            selected: filter == s,
                            onSelected: (_) => setState(() => filter = filter == s ? null : s),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: shown.isEmpty
                      ? const Center(child: Text('No orders match.'))
                      : LayoutBuilder(builder: (context, c) {
                          final cols = c.maxWidth > 760 ? 2 : 1;
                          final w = (c.maxWidth - (cols - 1) * 12) / cols;
                          return SingleChildScrollView(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                for (final o in shown)
                                  SizedBox(
                                    width: w,
                                    child: OrderCard(
                                      order: o,
                                      onAdvance: () => _advance(o),
                                      onCancel: () => _replace(o.cancel()),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onAdvance, required this.onCancel});

  final DeliveryOrder order;
  final VoidCallback onAdvance;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final cancelled = o.status == OrderStatus.cancelled;
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Color(0xFFE3E8EE))),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(o.id, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const Spacer(),
                Text('EGP ${o.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 4),
            Text(o.customer),
            Text(o.address, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 12),
            if (cancelled)
              const Chip(label: Text('Cancelled'), backgroundColor: Color(0xFFFEE2E2))
            else
              Timeline(status: o.status),
            const SizedBox(height: 8),
            if (o.courier != null && !cancelled)
              Row(children: [
                const Icon(Icons.two_wheeler, size: 18),
                const SizedBox(width: 6),
                Text('${o.courier}'),
                if (o.etaMinutes != null) Text('  -  arrives in about ${o.etaMinutes} min'),
              ]),
            if (o.isOpen) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  FilledButton(onPressed: onAdvance, child: Text('Mark ${o.next!.label.toLowerCase()}')),
                  const SizedBox(width: 8),
                  TextButton(onPressed: onCancel, child: const Text('Cancel order')),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class Timeline extends StatelessWidget {
  const Timeline({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final current = timeline.indexOf(status);
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        for (var i = 0; i < timeline.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                Row(children: [
                  Expanded(child: Container(height: 3, color: i == 0 ? Colors.transparent : (i <= current ? color : const Color(0xFFD5DCE3)))),
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i <= current ? color : Colors.white,
                      border: Border.all(color: i <= current ? color : const Color(0xFFD5DCE3), width: 2),
                    ),
                    child: i <= current ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
                  ),
                  Expanded(child: Container(height: 3, color: i == timeline.length - 1 ? Colors.transparent : (i < current ? color : const Color(0xFFD5DCE3)))),
                ]),
                const SizedBox(height: 4),
                Text(timeline[i].label, style: TextStyle(fontSize: 11, fontWeight: i == current ? FontWeight.w700 : FontWeight.w400)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
