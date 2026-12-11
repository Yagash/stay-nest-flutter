import 'package:flutter/material.dart';

import '../../../shared_widgets.dart';
import '../data/orders_repository.dart';

/// Server-driven table: search + filter + sort + pagination all trigger a
/// new fetch. Row tap opens a bottom sheet with actions.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.repository});

  final OrdersRepository? repository;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late final OrdersRepository _repo = widget.repository ?? OrdersRepository();

  final _pagination = AppPaginationController(pageSize: 10);
  String _query = '';
  Set<OrderStatus> _statuses = {};
  int _sortColumn = 1;
  bool _ascending = false;

  List<Order> _rows = const [];
  Set<Order> _selected = {};
  bool _loading = true;
  Object? _error;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _pagination.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    final request = ++_requestId; // ignore responses to outdated requests
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _repo.fetch(
        page: _pagination.page,
        pageSize: _pagination.pageSize,
        query: _query,
        statuses: _statuses,
        sortColumn: _sortColumn,
        ascending: _ascending,
      );
      if (!mounted || request != _requestId) return;
      _pagination.setTotalItems(result.totalItems);
      setState(() {
        _rows = result.items;
        _selected = {};
        _loading = false;
      });
    } catch (e) {
      if (!mounted || request != _requestId) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _resetToFirstPageAndFetch() {
    _pagination.goTo(1);
    _fetch();
  }

  Future<void> _openOrder(Order order) async {
    final action = await showAppBottomSheet<String>(
      context,
      title: 'Order ${order.id}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppListTile(title: 'Customer', trailing: Text(order.customer)),
          AppListTile(
            title: 'Total',
            trailing: Text('\$${order.total.toStringAsFixed(2)}'),
          ),
          AppListTile(
            title: 'Status',
            trailing: AppBadge(
              label: order.status.label,
              intent: order.status.intent,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Builder(
            builder: (sheetContext) => Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                AppButton(
                  label: 'Mark shipped',
                  variant: AppButtonVariant.secondary,
                  onPressed: order.status == OrderStatus.pending
                      ? () => Navigator.pop(sheetContext, 'ship')
                      : null,
                ),
                AppButton(
                  label: 'Cancel order',
                  variant: AppButtonVariant.destructive,
                  onPressed: order.status == OrderStatus.cancelled
                      ? null
                      : () => Navigator.pop(sheetContext, 'cancel'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (!mounted || action == null) return;

    if (action == 'cancel') {
      final confirmed = await showAppConfirmDialog(
        context,
        title: 'Cancel ${order.id}?',
        message:
            '${order.customer} will be refunded \$${order.total.toStringAsFixed(2)}.',
        confirmLabel: 'Cancel order',
        cancelLabel: 'Keep',
        isDestructive: true,
      );
      if (!confirmed || !mounted) return;
    }

    final newStatus = action == 'ship'
        ? OrderStatus.shipped
        : OrderStatus.cancelled;
    await AppLoadingOverlay.runWithLoading(
      context,
      () => _repo.updateStatus(order.id, newStatus),
      message: 'Updating…',
    );
    if (!mounted) return;
    await _fetch();
    if (!mounted) return;
    showAppSnackBar(
      context,
      'Order ${order.id} ${newStatus.label.toLowerCase()}',
      intent: AppIntent.success,
      actionLabel: 'Undo',
      onAction: () async {
        await _repo.updateStatus(order.id, order.status);
        if (mounted) _fetch();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(
        title: 'Orders',
        actions: [
          AppButton.icon(
            icon: Icons.bug_report_outlined,
            tooltip: 'Simulate network error',
            variant: AppButtonVariant.text,
            onPressed: () {
              _repo.failNextLoad = true;
              _fetch();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          AppSearchField(
            hint: 'Search by customer or order #',
            onChanged: (value) {
              _query = value;
              _resetToFirstPageAndFetch();
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppFilterChipGroup<OrderStatus>(
            options: OrderStatus.values,
            selected: _statuses,
            labelBuilder: (s) => s.label,
            onChanged: (value) {
              setState(() => _statuses = value);
              _resetToFirstPageAndFetch();
            },
          ),
          const SizedBox(height: AppSpacing.md),
          if (_selected.isNotEmpty) ...[
            AppAlert(
              intent: AppIntent.info,
              message: '${_selected.length} selected',
              actionLabel: 'Export',
              onAction: () => AppToast.show(
                context,
                'Exported ${_selected.length} orders',
                intent: AppIntent.success,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (_error != null)
            AppErrorState(
              title: 'Could not load orders',
              message: '$_error',
              onRetry: _fetch,
            )
          else if (!_loading && _rows.isEmpty)
            AppEmptyState(
              title: 'No orders found',
              message: 'Try a different search or filter.',
              icon: Icons.receipt_long_outlined,
              actionLabel: 'Clear filters',
              onAction: () {
                setState(() {
                  _statuses = {};
                  _query = '';
                });
                _resetToFirstPageAndFetch();
              },
            )
          else
            AppDataTable<Order>(
              rows: _rows,
              isLoading: _loading,
              striped: true,
              selectable: true,
              initialSortColumn: _sortColumn,
              initialAscending: _ascending,
              // Controlled sorting: the "server" sorts the whole data set.
              onSort: (column, ascending) {
                _sortColumn = column;
                _ascending = ascending;
                _resetToFirstPageAndFetch();
              },
              onSelectionChanged: (s) => setState(() => _selected = s),
              onRowTap: _openOrder,
              columns: [
                AppDataColumn(
                  label: 'Order',
                  valueGetter: (o) => o.id,
                  sortValue: (o) => o.id,
                ),
                AppDataColumn(
                  label: 'Date',
                  valueGetter: (o) =>
                      MaterialLocalizations.of(context).formatShortDate(o.date),
                  sortValue: (o) => o.date,
                ),
                AppDataColumn(
                  label: 'Customer',
                  valueGetter: (o) => o.customer,
                  sortValue: (o) => o.customer,
                ),
                AppDataColumn(
                  label: 'Total',
                  numeric: true,
                  valueGetter: (o) => '\$${o.total.toStringAsFixed(2)}',
                  sortValue: (o) => o.total,
                ),
                AppDataColumn(
                  label: 'Status',
                  cellBuilder: (context, o) =>
                      AppBadge(label: o.status.label, intent: o.status.intent),
                  sortValue: (o) => o.status.index,
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.md),
          ListenableBuilder(
            listenable: _pagination,
            builder: (context, _) => AppPagination(
              currentPage: _pagination.page,
              totalItems: _pagination.totalItems,
              pageSize: _pagination.pageSize,
              pageSizeOptions: const [5, 10, 20],
              enabled: !_loading,
              onPageChanged: (page) {
                _pagination.goTo(page);
                _fetch();
              },
              onPageSizeChanged: (size) {
                _pagination.setPageSize(size);
                _fetch();
              },
            ),
          ),
        ],
      ),
    );
  }
}
