import '../../../shared_widgets.dart';

enum OrderStatus {
  pending('Pending', AppIntent.warning),
  shipped('Shipped', AppIntent.info),
  delivered('Delivered', AppIntent.success),
  cancelled('Cancelled', AppIntent.error);

  const OrderStatus(this.label, this.intent);
  final String label;
  final AppIntent intent;
}

class Order {
  const Order({
    required this.id,
    required this.customer,
    required this.date,
    required this.total,
    required this.status,
  });

  final String id;
  final String customer;
  final DateTime date;
  final double total;
  final OrderStatus status;

  Order copyWith({OrderStatus? status}) => Order(
    id: id,
    customer: customer,
    date: date,
    total: total,
    status: status ?? this.status,
  );
}

/// Result of one page request — what a paginated REST API usually returns.
class OrdersPage {
  const OrdersPage(this.items, this.totalItems);
  final List<Order> items;
  final int totalItems;
}

/// Fake server-side paginated API: filtering, sorting and paging all happen
/// "on the server", so the screen only ever holds one page.
class OrdersRepository {
  OrdersRepository({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;
  bool failNextLoad = false;

  static const _customers = [
    'Priya Sharma',
    'Marcus Lee',
    'Ana Silva',
    'Kenji Ito',
    'Fatima Khan',
    'Liam Brown',
    'Sara Ali',
  ];

  late final List<Order> _all = List.generate(57, (i) {
    return Order(
      id: '#${1001 + i}',
      customer: _customers[i % _customers.length],
      date: DateTime(2026, 10, 12).subtract(Duration(days: i, hours: i * 3)),
      total: 20 + (i * 37 % 480) + 0.99,
      status: OrderStatus.values[(i * 7) % 4],
    );
  });

  Future<OrdersPage> fetch({
    required int page,
    required int pageSize,
    String query = '',
    Set<OrderStatus> statuses = const {},
    int sortColumn = 1,
    bool ascending = false,
  }) async {
    await Future<void>.delayed(delay);
    if (failNextLoad) {
      failNextLoad = false;
      throw Exception('Network timeout');
    }
    final q = query.toLowerCase();
    final filtered = _all.where((o) {
      final matchesQuery =
          q.isEmpty || o.customer.toLowerCase().contains(q) || o.id.contains(q);
      final matchesStatus = statuses.isEmpty || statuses.contains(o.status);
      return matchesQuery && matchesStatus;
    }).toList();

    int compare(Order a, Order b) => switch (sortColumn) {
      0 => a.id.compareTo(b.id),
      1 => a.date.compareTo(b.date),
      2 => a.customer.compareTo(b.customer),
      3 => a.total.compareTo(b.total),
      _ => a.status.index.compareTo(b.status.index),
    };
    filtered.sort((a, b) => ascending ? compare(a, b) : compare(b, a));

    return OrdersPage(filtered.pageSlice(page, pageSize), filtered.length);
  }

  Future<void> updateStatus(String id, OrderStatus status) async {
    await Future<void>.delayed(delay);
    final i = _all.indexWhere((o) => o.id == id);
    if (i != -1) _all[i] = _all[i].copyWith(status: status);
  }
}
