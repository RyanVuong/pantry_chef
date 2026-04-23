import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import 'pantry_providers.dart';

class AddIngredientSheet extends ConsumerStatefulWidget {
  const AddIngredientSheet({super.key});

  @override
  ConsumerState<AddIngredientSheet> createState() => _AddIngredientSheetState();
}

class _AddIngredientSheetState extends ConsumerState<AddIngredientSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _customNameController = TextEditingController();
  String _selectedCategory = AppConstants.commonIngredients.keys.first;
  String _searchQuery = '';

  // Tracks which common ingredients are selected before bulk-adding
  final Set<String> _pendingCommon = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _customNameController.dispose();
    super.dispose();
  }

  Future<void> _addCustom() async {
    final name = _customNameController.text.trim();
    if (name.isEmpty) return;
    await ref
        .read(pantryNotifierProvider.notifier)
        .addIngredient(name, _selectedCategory);
    _customNameController.clear();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _addSelected() async {
    if (_pendingCommon.isEmpty) return;
    final notifier = ref.read(pantryNotifierProvider.notifier);
    for (final name in _pendingCommon) {
      await notifier.addCommonIngredient(name);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          children: [
            // ── Handle ──────────────────────────────────────────────────
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Title ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    'Add Ingredient',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // ── Tabs ─────────────────────────────────────────────────────
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Browse common'),
                Tab(text: 'Add custom'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _CommonIngredientsTab(
                    scrollController: scrollController,
                    pending: _pendingCommon,
                    searchQuery: _searchQuery,
                    onSearchChanged: (q) =>
                        setState(() => _searchQuery = q),
                    onToggle: (name) =>
                        setState(() => _pendingCommon.contains(name)
                            ? _pendingCommon.remove(name)
                            : _pendingCommon.add(name)),
                    onAdd: _addSelected,
                  ),
                  _CustomIngredientTab(
                    nameController: _customNameController,
                    selectedCategory: _selectedCategory,
                    onCategoryChanged: (c) =>
                        setState(() => _selectedCategory = c),
                    onAdd: _addCustom,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Common ingredients tab ────────────────────────────────────────────────────
class _CommonIngredientsTab extends StatelessWidget {
  final ScrollController scrollController;
  final Set<String> pending;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onToggle;
  final VoidCallback onAdd;

  const _CommonIngredientsTab({
    required this.scrollController,
    required this.pending,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onToggle,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final allCategories = AppConstants.commonIngredients;
    final filtered = searchQuery.isEmpty
        ? allCategories
        : {
            for (final entry in allCategories.entries)
              if (entry.value.any((i) =>
                  i.toLowerCase().contains(searchQuery.toLowerCase())))
                entry.key: entry.value
                    .where((i) =>
                        i.toLowerCase().contains(searchQuery.toLowerCase()))
                    .toList(),
          };

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search ingredients…',
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
            onChanged: onSearchChanged,
          ),
        ),
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: filtered.entries.map((entry) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      entry.key,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: entry.value
                        .map((name) => _IngredientChip(
                              name: name,
                              selected: pending.contains(name),
                              onTap: () => onToggle(name),
                            ))
                        .toList(),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
        if (pending.isNotEmpty)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: Text('Add ${pending.length} ingredient'
                    '${pending.length > 1 ? 's' : ''}'),
              ),
            ),
          ),
      ],
    );
  }
}

class _IngredientChip extends StatelessWidget {
  final String name;
  final bool selected;
  final VoidCallback onTap;

  const _IngredientChip({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? cs.primaryContainer : cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? cs.primary : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(Icons.check, size: 14, color: cs.primary),
              ),
            Text(
              name,
              style: TextStyle(
                color: selected ? cs.onPrimaryContainer : cs.onSurface,
                fontWeight:
                    selected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Custom ingredient tab ─────────────────────────────────────────────────────
class _CustomIngredientTab extends StatelessWidget {
  final TextEditingController nameController;
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onAdd;

  const _CustomIngredientTab({
    required this.nameController,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final categories = AppConstants.commonIngredients.keys.toList();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          TextField(
            controller: nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Ingredient name',
              prefixIcon: Icon(Icons.eco_outlined),
            ),
            onSubmitted: (_) => onAdd(),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: selectedCategory,
            decoration: const InputDecoration(
              labelText: 'Category',
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => v != null ? onCategoryChanged(v) : null,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add to pantry'),
          ),
        ],
      ),
    );
  }
}
