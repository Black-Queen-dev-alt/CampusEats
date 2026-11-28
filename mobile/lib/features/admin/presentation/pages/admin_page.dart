import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:campus_eats_mobile/app/di/injection.dart';
import 'package:campus_eats_mobile/core/theme/app_spacing.dart';
import 'package:campus_eats_mobile/core/widgets/state_view.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/admin_catalog_bloc.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/admin_catalog_event.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/admin_catalog_state.dart';
import 'package:campus_eats_mobile/features/auth/presentation/widgets/logout_button.dart';
import 'package:campus_eats_mobile/features/menu/domain/dish.dart';
import 'package:campus_eats_mobile/features/time_slots/domain/time_slot.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage>
    with SingleTickerProviderStateMixin {
  late final AdminCatalogBloc _bloc;
  late final TabController _tabs;
  late String _date;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _bloc = getIt<AdminCatalogBloc>();
    final now = DateTime.now();
    _date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    _bloc.add(AdminCatalogRequested(_date));
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Administration'),
          actions: const [LogoutButton()],
          bottom: TabBar(
            controller: _tabs,
            tabs: const [
              Tab(text: 'Plats'),
              Tab(text: 'Menus'),
              Tab(text: 'Créneaux'),
            ],
          ),
        ),
        body: BlocConsumer<AdminCatalogBloc, AdminCatalogState>(
          listener: (context, state) {
            if (state is AdminCatalogFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.failure.message)));
            }
          },
          builder: (context, state) {
            if (state is AdminCatalogLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is AdminCatalogFailure) {
              return StateView(
                failure: state.failure,
                onRetry: () => _bloc.add(AdminCatalogRequested(_date)),
              );
            }
            final dishes = state is AdminCatalogLoaded
                ? state.dishes
                : const <Dish>[];
            final slots = state is AdminCatalogLoaded
                ? state.slots
                : const <TimeSlot>[];
            return TabBarView(
              controller: _tabs,
              children: [
                _DishesTab(
                  dishes: dishes,
                  onCreate: () => _showDishDialog(context),
                  onEdit: (dish) => _showDishDialog(context, dish: dish),
                ),
                _MenuTab(
                  date: _date,
                  dishes: dishes,
                  onSave: (items, published) => _bloc.add(
                    MenuSaved({
                      'date': _date,
                      'items': items,
                      'isPublished': published,
                    }),
                  ),
                  onDateChanged: (value) {
                    setState(() => _date = value);
                    _bloc.add(AdminCatalogRequested(value));
                  },
                ),
                _SlotsTab(
                  date: _date,
                  slots: slots,
                  onCreate: () => _showSlotDialog(context),
                  onEdit: (slot) => _showSlotDialog(context, slot: slot),
                  onDateChanged: (value) {
                    setState(() => _date = value);
                    _bloc.add(AdminCatalogRequested(value));
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _showDishDialog(BuildContext context, {Dish? dish}) async {
    final name = TextEditingController(text: dish?.name ?? '');
    final description = TextEditingController(text: dish?.description ?? '');
    final price = TextEditingController(
      text: dish == null ? '' : (dish.priceInCents / 100).toStringAsFixed(2),
    );
    var category = dish?.category ?? 'plat';
    var available = dish?.isAvailable ?? true;
    var vegetarian = dish?.isVegetarian ?? false;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(dish == null ? 'Ajouter un plat' : 'Modifier le plat'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Nom'),
                ),
                TextField(
                  controller: description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                TextField(
                  controller: price,
                  decoration: const InputDecoration(labelText: 'Prix (€)'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  items: const [
                    DropdownMenuItem(value: 'entree', child: Text('Entrée')),
                    DropdownMenuItem(value: 'plat', child: Text('Plat')),
                    DropdownMenuItem(value: 'dessert', child: Text('Dessert')),
                    DropdownMenuItem(value: 'boisson', child: Text('Boisson')),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => category = value ?? 'plat'),
                  decoration: const InputDecoration(labelText: 'Catégorie'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Disponible'),
                  value: available,
                  onChanged: (value) => setDialogState(() => available = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Végétarien'),
                  value: vegetarian,
                  onChanged: (value) =>
                      setDialogState(() => vegetarian = value),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;
    final euros = double.tryParse(price.text.replaceAll(',', '.'));
    if (name.text.trim().isEmpty ||
        description.text.trim().isEmpty ||
        euros == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complétez tous les champs requis')),
      );
      return;
    }
    final data = <String, dynamic>{
      'name': name.text.trim(),
      'description': description.text.trim(),
      'priceInCents': (euros * 100).round(),
      'category': category,
      'photoUrl': dish?.photoUrl,
      'allergens': dish?.allergens ?? <String>[],
      'isVegetarian': vegetarian,
      'isActive': available,
      'isAvailable': available,
    };
    if (dish == null) {
      _bloc.add(DishCreated(data));
    } else {
      _bloc.add(DishUpdated(dish.id, data));
    }
  }

  Future<void> _showSlotDialog(BuildContext context, {TimeSlot? slot}) async {
    final start = TextEditingController(text: slot?.startTime ?? '12:00');
    final end = TextEditingController(text: slot?.endTime ?? '12:15');
    final capacity = TextEditingController(
      text: slot == null ? '20' : '${slot.capacity}',
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          slot == null ? 'Ajouter un créneau' : 'Modifier le créneau',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: start,
              decoration: const InputDecoration(labelText: 'Début (HH:mm)'),
            ),
            TextField(
              controller: end,
              decoration: const InputDecoration(labelText: 'Fin (HH:mm)'),
            ),
            TextField(
              controller: capacity,
              decoration: const InputDecoration(labelText: 'Capacité'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final parsedCapacity = int.tryParse(capacity.text);
    if (parsedCapacity == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Capacité invalide')));
      return;
    }
    final data = <String, dynamic>{
      'date': slot?.date ?? _date,
      'startTime': start.text.trim(),
      'endTime': end.text.trim(),
      'capacity': parsedCapacity,
    };
    if (slot == null) {
      _bloc.add(SlotCreated(data));
    } else {
      _bloc.add(SlotUpdated(slot.id, data));
    }
  }
}

class _DishesTab extends StatelessWidget {
  const _DishesTab({
    required this.dishes,
    required this.onCreate,
    required this.onEdit,
  });

  final List<Dish> dishes;
  final VoidCallback onCreate;
  final ValueChanged<Dish> onEdit;

  @override
  Widget build(BuildContext context) {
    if (dishes.isEmpty) {
      return StateView(
        isEmpty: true,
        emptyTitle: 'Aucun plat',
        emptyMessage: 'Ajoutez le premier plat du catalogue.',
        emptyActionLabel: 'Ajouter',
        onEmptyAction: onCreate,
      );
    }
    return Stack(
      children: [
        ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.m),
          itemCount: dishes.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s),
          itemBuilder: (context, index) {
            final dish = dishes[index];
            return Card(
              child: ListTile(
                onTap: () => onEdit(dish),
                title: Text(dish.name),
                subtitle: Text(
                  '${dish.category} · ${(dish.priceInCents / 100).toStringAsFixed(2).replaceAll('.', ',')} €',
                ),
                trailing: Text(dish.isAvailable ? 'Disponible' : 'Inactif'),
              ),
            );
          },
        ),
        Positioned(
          right: AppSpacing.m,
          bottom: AppSpacing.m,
          child: FloatingActionButton(
            tooltip: 'Ajouter un plat',
            onPressed: onCreate,
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}

class _MenuTab extends StatefulWidget {
  const _MenuTab({
    required this.date,
    required this.dishes,
    required this.onSave,
    required this.onDateChanged,
  });

  final String date;
  final List<Dish> dishes;
  final void Function(List<Map<String, dynamic>>, bool published) onSave;
  final ValueChanged<String> onDateChanged;

  @override
  State<_MenuTab> createState() => _MenuTabState();
}

class _MenuTabState extends State<_MenuTab> {
  final Set<String> _selected = {};
  bool _published = true;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.m),
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Date : ${widget.date}'),
          trailing: TextButton(
            onPressed: () async {
              final today = DateTime.tryParse(widget.date) ?? DateTime.now();
              final date = await showDatePicker(
                context: context,
                initialDate: today,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (date != null) {
                widget.onDateChanged(
                  '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
                );
              }
            },
            child: const Text('Changer'),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Publier le menu'),
          value: _published,
          onChanged: (value) => setState(() => _published = value),
        ),
        const Divider(),
        if (widget.dishes.isEmpty)
          const Text('Aucun plat disponible dans le catalogue.')
        else
          for (final dish in widget.dishes)
            CheckboxListTile(
              value: _selected.contains(dish.id),
              title: Text(dish.name),
              subtitle: Text(dish.category),
              onChanged: dish.isAvailable
                  ? (value) => setState(() {
                      if (value == true) {
                        _selected.add(dish.id);
                      } else {
                        _selected.remove(dish.id);
                      }
                    })
                  : null,
            ),
        const SizedBox(height: AppSpacing.m),
        SizedBox(
          height: AppSpacing.buttonHeight,
          child: FilledButton(
            onPressed: _selected.isEmpty
                ? null
                : () => widget.onSave(
                    _selected
                        .map((id) => {'dishId': id, 'isAvailable': true})
                        .toList(),
                    _published,
                  ),
            child: const Text('Enregistrer le menu'),
          ),
        ),
      ],
    );
  }
}

class _SlotsTab extends StatelessWidget {
  const _SlotsTab({
    required this.date,
    required this.slots,
    required this.onCreate,
    required this.onEdit,
    required this.onDateChanged,
  });

  final String date;
  final List<TimeSlot> slots;
  final VoidCallback onCreate;
  final ValueChanged<TimeSlot> onEdit;
  final ValueChanged<String> onDateChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Row(
            children: [
              Expanded(child: Text('Créneaux du $date')),
              TextButton(
                onPressed: () async {
                  final initial = DateTime.tryParse(date) ?? DateTime.now();
                  final selected = await showDatePicker(
                    context: context,
                    initialDate: initial,
                    firstDate: DateTime.now().subtract(
                      const Duration(days: 365),
                    ),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (selected != null) {
                    onDateChanged(
                      '${selected.year}-${selected.month.toString().padLeft(2, '0')}-${selected.day.toString().padLeft(2, '0')}',
                    );
                  }
                },
                child: const Text('Changer'),
              ),
            ],
          ),
        ),
        Expanded(
          child: slots.isEmpty
              ? StateView(
                  isEmpty: true,
                  emptyTitle: 'Aucun créneau',
                  emptyMessage: 'Ajoutez un créneau pour cette date.',
                  emptyActionLabel: 'Ajouter',
                  onEmptyAction: onCreate,
                )
              : Stack(
                  children: [
                    ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.m),
                      itemCount: slots.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.s),
                      itemBuilder: (context, index) {
                        final slot = slots[index];
                        return Card(
                          child: ListTile(
                            onTap: () => onEdit(slot),
                            title: Text('${slot.startTime} - ${slot.endTime}'),
                            subtitle: Text(
                              'Capacité : ${slot.capacity} · Places restantes : ${slot.remaining}',
                            ),
                          ),
                        );
                      },
                    ),
                    Positioned(
                      right: AppSpacing.m,
                      bottom: AppSpacing.m,
                      child: FloatingActionButton(
                        tooltip: 'Ajouter un créneau',
                        onPressed: onCreate,
                        child: const Icon(Icons.add),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
