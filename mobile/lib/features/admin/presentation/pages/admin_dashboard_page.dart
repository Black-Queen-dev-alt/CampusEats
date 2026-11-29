import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_eats_mobile/app/di/injection.dart';
import 'package:campus_eats_mobile/core/theme/app_spacing.dart';
import 'package:campus_eats_mobile/features/admin/domain/dashboard.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/dashboard_cubit.dart';
import 'package:campus_eats_mobile/features/auth/presentation/widgets/logout_button.dart';
import 'package:campus_eats_mobile/features/menu/presentation/widgets/menu_formatters.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late final DashboardCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<DashboardCubit>();
    if (_cubit.state is! DashboardLoading) _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: const _AdminDashboardView(),
    );
  }
}

class _AdminDashboardView extends StatelessWidget {
  const _AdminDashboardView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () => context.read<DashboardCubit>().refresh(),
            icon: const Icon(Icons.refresh),
          ),
          const LogoutButton(),
        ],
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading || state is DashboardInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is DashboardError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.m),
                    FilledButton.icon(
                      onPressed: () => context.read<DashboardCubit>().refresh(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is! DashboardLoaded) return const SizedBox.shrink();

          final dashboard = state.dashboard;
          final refreshedAt = state.refreshedAt;
          return RefreshIndicator(
            onRefresh: () => context.read<DashboardCubit>().refresh(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.m),
              children: [
                Text(
                  'Données actualisées à ${refreshedAt.hour.toString().padLeft(2, '0')}:${refreshedAt.minute.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Vue d’ensemble · ${dashboard.date}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.m),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 600 ? 4 : 2;
                    final width =
                        (constraints.maxWidth - AppSpacing.s * (columns - 1)) /
                        columns;
                    return Wrap(
                      spacing: AppSpacing.s,
                      runSpacing: AppSpacing.s,
                      children: [
                        _DashboardMetric(
                          width: width,
                          icon: Icons.receipt_long_outlined,
                          label: 'Commandes aujourd’hui',
                          value: '${dashboard.ordersToday}',
                        ),
                        _DashboardMetric(
                          width: width,
                          icon: Icons.restaurant_menu_outlined,
                          label: 'Menus publiés',
                          value:
                              '${dashboard.publishedMenus}/${dashboard.totalMenus}',
                        ),
                        _DashboardMetric(
                          width: width,
                          icon: Icons.schedule_outlined,
                          label: 'Créneaux à venir',
                          value:
                              '${dashboard.availableSlots + dashboard.fullSlots}',
                          detail:
                              '${dashboard.availableSlots} disponibles · ${dashboard.fullSlots} complets',
                        ),
                        _DashboardMetric(
                          width: width,
                          icon: Icons.payments_outlined,
                          label: 'Montant des commandes',
                          value: formatPrice(dashboard.totalOrderValueInFcfa),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.m),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.inventory_2_outlined),
                    title: const Text('Gérer les activités'),
                    subtitle: const Text(
                      'Plats, menus, commandes, créneaux et personnel',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/admin/manage'),
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  'Commandes récentes (${dashboard.recentOrders.length})',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.s),
                if (dashboard.recentOrders.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.m),
                      child: Text('Aucune commande récente.'),
                    ),
                  )
                else
                  for (final order in dashboard.recentOrders)
                    _RecentOrderTile(order: order),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DashboardMetric extends StatelessWidget {
  const _DashboardMetric({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
    this.detail,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: AppSpacing.s),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              if (detail != null)
                Text(
                  detail!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentOrderTile extends StatelessWidget {
  const _RecentOrderTile({required this.order});

  final RecentOrder order;

  @override
  Widget build(BuildContext context) {
    final time = order.startTime.isEmpty
        ? 'Horaire non défini'
        : '${order.startTime} - ${order.endTime}';
    return Card(
      child: ListTile(
        leading: const Icon(Icons.receipt_long_outlined),
        title: Text(
          order.id.isEmpty
              ? order.studentName
              : 'Commande ${order.id.substring(0, order.id.length < 8 ? order.id.length : 8)}',
        ),
        subtitle: Text(
          '${order.studentName} · $time · ${_orderStatusLabel(order.status)}',
        ),
      ),
    );
  }
}

String _orderStatusLabel(String status) => switch (status) {
  'received' => 'Reçue',
  'preparing' => 'En préparation',
  'ready' => 'Prête',
  'withdrawn' => 'Retirée',
  'cancelled' => 'Annulée',
  _ => status,
};
