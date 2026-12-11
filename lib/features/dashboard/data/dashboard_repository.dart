/// Numbers shown on the dashboard.
class DashboardStats {
  const DashboardStats({
    required this.revenue,
    required this.orders,
    required this.customers,
    required this.conversionRate,
    required this.monthlyRevenue,
    required this.monthlyOrders,
    required this.trafficSources,
    required this.salesGoalProgress,
  });

  final double revenue;
  final int orders;
  final int customers;
  final double conversionRate;
  final List<double> monthlyRevenue;
  final List<double> monthlyOrders;
  final Map<String, double> trafficSources;
  final double salesGoalProgress;
}

/// Fake API. Swap the body of [load] for a real HTTP call later — the
/// screen only depends on this class.
class DashboardRepository {
  DashboardRepository({this.delay = const Duration(milliseconds: 600)});

  final Duration delay;

  /// When true the next [load] throws, to demo the error state.
  bool failNextLoad = false;

  int _refreshes = 0;

  Future<DashboardStats> load() async {
    await Future<void>.delayed(delay);
    if (failNextLoad) {
      failNextLoad = false;
      throw Exception('Server returned 503');
    }
    final bump = _refreshes++ * 3.0;
    return DashboardStats(
      revenue: 48250 + bump * 100,
      orders: 1284 + bump.toInt(),
      customers: 892,
      conversionRate: 3.4,
      monthlyRevenue: [32, 38, 35, 44, 41, 52 + bump],
      monthlyOrders: [210, 240, 228, 265, 251, 290 + bump],
      trafficSources: const {
        'Search': 42,
        'Social': 26,
        'Direct': 20,
        'Email': 12,
      },
      salesGoalProgress: 0.72,
    );
  }
}
