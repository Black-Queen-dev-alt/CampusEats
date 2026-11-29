import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:campus_eats_mobile/app/di/injection.dart';
import 'package:campus_eats_mobile/core/theme/app_spacing.dart';
import 'package:campus_eats_mobile/core/widgets/state_view.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/admin_catalog_bloc.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/admin_catalog_event.dart';
import 'package:campus_eats_mobile/features/admin/presentation/bloc/admin_catalog_state.dart';
import 'package:campus_eats_mobile/features/admin/presentation/pages/staff_tab.dart';
import 'package:campus_eats_mobile/features/auth/presentation/widgets/logout_button.dart';
import 'package:campus_eats_mobile/features/kitchen/presentation/pages/kitchen_page.dart';
import 'package:campus_eats_mobile/features/menu/domain/daily_menu.dart';
import 'package:campus_eats_mobile/features/menu/domain/dish.dart';
import 'package:campus_eats_mobile/features/menu/presentation/widgets/menu_formatters.dart';
import 'package:campus_eats_mobile/features/time_slots/domain/time_slot.dart';
import 'package:campus_eats_mobile/core/errors/failure.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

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

    final tabIndex = widget.initialTabIndex;
    _tabs = TabController(
      length: 5,
      initialIndex: tabIndex >= 0 && tabIndex < 5 ? tabIndex : 0,
      vsync: this,
    );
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
          title: const Text('Gestion'),
          actions: const [LogoutButton()],
          bottom: TabBar(
            controller: _tabs,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Plats'),
              Tab(text: 'Menus'),
              Tab(text: 'Créneaux'),
              Tab(text: 'Personnel'),
              Tab(text: 'Commandes'),
            ],
          ),
        ),
        body: BlocConsumer<AdminCatalogBloc, AdminCatalogState>(
          buildWhen: (_, state) => state is! AdminCatalogSuccess,
          listener: (context, state) {
            if (state is AdminCatalogFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.failure.message)));
            } else if (state is AdminCatalogSuccess) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            final dishes = state is AdminCatalogLoaded
                ? state.dishes
                : const <Dish>[];

            final slots = state is AdminCatalogLoaded
                ? state.slots
                : const <TimeSlot>[];
            final menu = state is AdminCatalogLoaded ? state.menu : null;
            final menuIsPublished = state is AdminCatalogLoaded
                ? state.menuIsPublished
                : true;

            final catalogIsLoading = state is AdminCatalogLoading;
            final catalogHasFailed = state is AdminCatalogFailure;

            return TabBarView(
              controller: _tabs,
              children: [
                _buildCatalogTab(
                  loading: catalogIsLoading,
                  failed: catalogHasFailed,
                  child: _DishesTab(
                    dishes: dishes,
                    onCreate: () => _showDishDialog(context),
                    onEdit: (dish) => _showDishDialog(context, dish: dish),
                  ),
                ),
                _buildCatalogTab(
                  loading: catalogIsLoading,
                  failed: catalogHasFailed,
                  child: _MenuTab(
                    date: _date,
                    dishes: dishes,
                    menu: menu,
                    menuIsPublished: menuIsPublished,
                    onSave: (menuId, items, published) {
                      _bloc.add(
                        MenuSaved({
                          'date': _date,
                          'items': items,
                          'isPublished': published,
                        }, id: menuId),
                      );
                    },
                    onDateChanged: (value) {
                      setState(() => _date = value);
                      _bloc.add(AdminCatalogRequested(value));
                    },
                  ),
                ),
                _buildCatalogTab(
                  loading: catalogIsLoading,
                  failed: catalogHasFailed,
                  child: _SlotsTab(
                    date: _date,
                    slots: slots,
                    onCreate: () => _showSlotDialog(context),
                    onEdit: (slot) => _showSlotDialog(context, slot: slot),
                    onDateChanged: (value) {
                      setState(() => _date = value);
                      _bloc.add(AdminCatalogRequested(value));
                    },
                  ),
                ),
                const StaffTab(),
                const KitchenPage(embedded: true),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCatalogTab({
    required bool loading,
    required bool failed,
    required Widget child,
  }) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (failed) {
      return StateView(
        failure: const ServerFailure('Impossible de charger le catalogue.'),
        onRetry: () => _bloc.add(AdminCatalogRequested(_date)),
      );
    }

    return child;
  }

  Future<void> _showDishDialog(BuildContext context, {Dish? dish}) async {
    final name = TextEditingController(text: dish?.name ?? '');
    final description = TextEditingController(text: dish?.description ?? '');
    final price = TextEditingController(
      text: dish == null ? '' : dish.priceInFcfa.toString(),
    );

    var category = dish?.category ?? 'plat';
    var active = dish?.isActive ?? true;
    var vegetarian = dish?.isVegetarian ?? false;
    XFile? selectedPhoto;
    Uint8List? selectedPhotoBytes;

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
                  decoration: const InputDecoration(labelText: 'Prix (FCFA)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppSpacing.m),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Photo du plat (facultative)',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const SizedBox(height: AppSpacing.s),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusS),
                  child: SizedBox(
                    width: double.infinity,
                    height: 150,
                    child: selectedPhotoBytes != null
                        ? Image.memory(selectedPhotoBytes!, fit: BoxFit.cover)
                        : dish?.photoUrl != null && dish!.photoUrl!.isNotEmpty
                        ? Image.network(
                            dish.photoUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const _PhotoPlaceholder(),
                          )
                        : const _PhotoPlaceholder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.s),
                OutlinedButton.icon(
                  onPressed: () async {
                    final photo = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 85,
                      maxWidth: 1600,
                    );
                    if (photo == null) return;

                    try {
                      final bytes = await photo.readAsBytes();
                      setDialogState(() {
                        selectedPhoto = photo;
                        selectedPhotoBytes = bytes;
                      });
                    } catch (error) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Impossible de lire la photo : $error'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(
                    selectedPhoto == null
                        ? 'Choisir une photo'
                        : 'Changer la photo',
                  ),
                ),
                const Text(
                  'Formats acceptés : JPG, PNG ou WEBP (5 Mo maximum).',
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
                  title: const Text('Actif dans le catalogue'),
                  value: active,
                  onChanged: (value) => setDialogState(() => active = value),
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

    final priceInFcfa = int.tryParse(price.text.trim());

    if (name.text.trim().isEmpty ||
        description.text.trim().isEmpty ||
        priceInFcfa == null ||
        priceInFcfa < 0) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complétez correctement les champs requis'),
        ),
      );
      return;
    }

    final data = <String, dynamic>{
      'name': name.text.trim(),
      'description': description.text.trim(),
      'priceInFcfa': priceInFcfa,
      'category': category,
      'photoUrl': dish?.photoUrl,
      'allergens': dish?.allergens ?? <String>[],
      'isVegetarian': vegetarian,
      'isActive': active,
    };

    if (dish == null) {
      _bloc.add(DishCreated(data, image: selectedPhoto));
    } else {
      _bloc.add(DishUpdated(dish.id, data, image: selectedPhoto));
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

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: const Center(child: Icon(Icons.restaurant_rounded, size: 42)),
  );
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
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusS),
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: dish.photoUrl == null || dish.photoUrl!.isEmpty
                        ? const _PhotoPlaceholder()
                        : Image.network(
                            dish.photoUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const _PhotoPlaceholder(),
                          ),
                  ),
                ),
                title: Text(dish.name),
                subtitle: Text(
                  '${dish.category} · ${formatPrice(dish.priceInFcfa)}',
                ),
                trailing: Text(dish.isActive ? 'Actif' : 'Inactif'),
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
    required this.menu,
    required this.menuIsPublished,
    required this.onSave,
    required this.onDateChanged,
  });

  final String date;
  final List<Dish> dishes;
  final DailyMenu? menu;
  final bool menuIsPublished;
  final void Function(
    String? menuId,
    List<Map<String, dynamic>> items,
    bool published,
  )
  onSave;
  final ValueChanged<String> onDateChanged;

  @override
  State<_MenuTab> createState() => _MenuTabState();
}

class _MenuTabState extends State<_MenuTab> {
  final Set<String> _selected = {};
  late bool _published;

  @override
  void initState() {
    super.initState();
    _syncMenu();
  }

  @override
  void didUpdateWidget(covariant _MenuTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date ||
        oldWidget.menu != widget.menu ||
        oldWidget.menuIsPublished != widget.menuIsPublished) {
      _syncMenu();
    }
  }

  void _syncMenu() {
    _selected
      ..clear()
      ..addAll(widget.menu?.dishes.map((dish) => dish.id) ?? const []);
    _published = widget.menuIsPublished;
  }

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
              onChanged: dish.isActive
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
                : () {
                    final existingItems = {
                      for (final dish in widget.menu?.dishes ?? const <Dish>[])
                        dish.id: dish,
                    };
                    final items = _selected.map((id) {
                      final existing = existingItems[id];
                      return {
                        'dishId': id,
                        'isAvailable': existing?.isAvailable ?? true,
                        if (existing?.dailyStockLimit != null)
                          'dailyStockLimit': existing!.dailyStockLimit,
                      };
                    }).toList();
                    widget.onSave(widget.menu?.id, items, _published);
                  },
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
