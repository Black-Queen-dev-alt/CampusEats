import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:campus_eats_mobile/app/di/injection.dart';
import 'package:campus_eats_mobile/core/theme/app_spacing.dart';
import 'package:campus_eats_mobile/core/widgets/state_view.dart';
import 'package:campus_eats_mobile/features/auth/presentation/widgets/logout_button.dart';
import 'package:campus_eats_mobile/features/kitchen/presentation/bloc/kitchen_orders_bloc.dart';
import 'package:campus_eats_mobile/features/kitchen/presentation/bloc/kitchen_orders_event.dart';
import 'package:campus_eats_mobile/features/kitchen/presentation/bloc/kitchen_orders_state.dart';
import 'package:campus_eats_mobile/features/orders/domain/order.dart';
import 'package:campus_eats_mobile/features/time_slots/presentation/bloc/time_slots_bloc.dart';
import 'package:campus_eats_mobile/features/time_slots/presentation/bloc/time_slots_event.dart';
import 'package:campus_eats_mobile/features/time_slots/presentation/bloc/time_slots_state.dart';

class KitchenPage extends StatefulWidget {
  const KitchenPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<KitchenPage> createState() => _KitchenPageState();
}

class _KitchenPageState extends State<KitchenPage> {
  late final TimeSlotsBloc _slotsBloc;
  late final KitchenOrdersBloc _ordersBloc;
  late DateTime _selectedDate;
  String? _selectedSlotId;

  String get _date =>
      '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    _slotsBloc = getIt<TimeSlotsBloc>();
    _ordersBloc = getIt<KitchenOrdersBloc>();
    _selectedDate = DateTime.now();
    _slotsBloc.add(TimeSlotsRequested(_date));
    _ordersBloc.add(const KitchenStatusFilterChanged(null));
  }

  Future<void> _selectDate() async {
    final today = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year, today.month, today.day + 6),
    );
    if (date == null || !mounted) return;
    if (date.year == _selectedDate.year &&
        date.month == _selectedDate.month &&
        date.day == _selectedDate.day) {
      return;
    }

    setState(() {
      _selectedDate = DateTime(date.year, date.month, date.day);
      _selectedSlotId = null;
    });
    _ordersBloc.add(const KitchenSlotChanged(null));
    _slotsBloc.add(TimeSlotsRequested(_date));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _slotsBloc),
        BlocProvider.value(value: _ordersBloc),
      ],
      child: Scaffold(
        appBar: widget.embedded
            ? null
            : AppBar(
                title: const Text('Cuisine'),
                actions: const [LogoutButton()],
              ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Commandes du ${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _selectDate,
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: const Text('Changer'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s),
                  Row(
                    children: [
                      Expanded(
                        child: BlocBuilder<TimeSlotsBloc, TimeSlotsState>(
                          builder: (context, state) {
                            if (state is TimeSlotsLoaded &&
                                state.date == _date) {
                              if (_selectedSlotId == null &&
                                  state.slots.isNotEmpty) {
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  if (!mounted) return;
                                  setState(
                                    () =>
                                        _selectedSlotId = state.slots.first.id,
                                  );
                                  _ordersBloc.add(
                                    KitchenSlotChanged(state.slots.first.id),
                                  );
                                });
                              }
                              return DropdownButtonFormField<String>(
                                initialValue: _selectedSlotId,
                                decoration: const InputDecoration(
                                  labelText: 'Créneau',
                                  border: OutlineInputBorder(),
                                ),
                                items: state.slots
                                    .map(
                                      (slot) => DropdownMenuItem(
                                        value: slot.id,
                                        child: Text(
                                          '${slot.startTime} - ${slot.endTime}',
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  setState(() => _selectedSlotId = value);
                                  _ordersBloc.add(KitchenSlotChanged(value));
                                },
                              );
                            }
                            if (state is TimeSlotsLoaded) {
                              return const LinearProgressIndicator();
                            }
                            if (state is TimeSlotsEmpty) {
                              return const Text(
                                'Aucun créneau pour cette date.',
                              );
                            }
                            if (state is TimeSlotsFailure) {
                              return Text(state.failure.message);
                            }
                            return const LinearProgressIndicator();
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s),
                      IconButton(
                        tooltip: 'Actualiser les commandes',
                        onPressed: _selectedSlotId == null
                            ? null
                            : () => _ordersBloc.add(
                                const KitchenOrdersRequested(),
                              ),
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'Toutes',
                      onTap: () => _ordersBloc.add(
                        const KitchenStatusFilterChanged(null),
                      ),
                    ),
                    _FilterChip(
                      label: 'Reçues',
                      onTap: () => _ordersBloc.add(
                        const KitchenStatusFilterChanged('received'),
                      ),
                    ),
                    _FilterChip(
                      label: 'En préparation',
                      onTap: () => _ordersBloc.add(
                        const KitchenStatusFilterChanged('preparing'),
                      ),
                    ),
                    _FilterChip(
                      label: 'Prêtes',
                      onTap: () => _ordersBloc.add(
                        const KitchenStatusFilterChanged('ready'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: BlocConsumer<KitchenOrdersBloc, KitchenOrdersState>(
                listener: (context, state) {
                  if (state is KitchenOrdersFailure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.failure.message)),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is KitchenOrdersLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is KitchenOrdersEmpty) {
                    return const StateView(
                      isEmpty: true,
                      emptyTitle: 'Aucune commande',
                      emptyMessage: 'Aucune commande sur ce créneau.',
                    );
                  }
                  if (state is KitchenOrdersFailure) {
                    return StateView(
                      failure: state.failure,
                      onRetry: () =>
                          _ordersBloc.add(const KitchenOrdersRequested()),
                    );
                  }
                  if (state is! KitchenOrdersLoaded) {
                    return const SizedBox.shrink();
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.m),
                    itemCount: state.orders.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.s),
                    itemBuilder: (context, index) {
                      final order = state.orders[index];
                      final action = _nextStatus(order.status);
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.m),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Commande ${order.number}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text('Statut : ${order.status.label}'),
                              for (final item in order.items)
                                Text('${item.quantity} × ${item.name}'),
                              if (action != null) ...[
                                const SizedBox(height: AppSpacing.s),
                                SizedBox(
                                  width: double.infinity,
                                  height: AppSpacing.buttonHeight,
                                  child: FilledButton(
                                    onPressed: () => _ordersBloc.add(
                                      KitchenStatusChangeRequested(
                                        order.id,
                                        action.status,
                                      ),
                                    ),
                                    child: Text(action.label),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  ({String status, String label})? _nextStatus(OrderStatus status) {
    return switch (status) {
      OrderStatus.received => (
        status: 'preparing',
        label: 'Démarrer la préparation',
      ),
      OrderStatus.preparing => (status: 'ready', label: 'Marquer comme prête'),
      OrderStatus.ready => (status: 'withdrawn', label: 'Valider le retrait'),
      _ => null,
    };
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.s),
      child: ActionChip(label: Text(label), onPressed: onTap),
    );
  }
}
