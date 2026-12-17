import 'package:flutter/material.dart';

import '../models/pc_component.dart';
import '../state/build_state.dart';
import '../widgets/app_drawer.dart';
import 'component_detail_screen.dart';
import 'component_form_screen.dart';

class ComponentsListScreen extends StatefulWidget {
  const ComponentsListScreen({
    super.key,
    required this.buildState,
  });

  final BuildState buildState;

  @override
  State<ComponentsListScreen> createState() => _ComponentsListScreenState();
}

class _ComponentsListScreenState extends State<ComponentsListScreen> {
  late Future<List<PcComponent>> _componentsFuture;

  @override
  void initState() {
    super.initState();
    _componentsFuture = widget.buildState.loadComponents();
  }

  void _reload({bool simulateError = false}) {
    setState(() {
      _componentsFuture =
          widget.buildState.loadComponents(simulateError: simulateError);
    });
  }

  Future<void> _openCreateForm() async {
    final bool? created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) => ComponentFormScreen(
          buildState: widget.buildState,
        ),
      ),
    );

    if (created == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Component added to your PC build.')),
        );
    }
  }

  Future<void> _openDetail(PcComponent component) async {
    final bool? deleted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) => ComponentDetailScreen(
          component: component,
          buildState: widget.buildState,
        ),
      ),
    );

    if (deleted == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Deleted "${component.name}".')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      drawer: AppDrawer(
        buildState: widget.buildState,
        onCreateComponent: _openCreateForm,
        onReloadComponents: _reload,
      ),
      appBar: AppBar(
        title: const Text('PC Build Tracker'),
        actions: <Widget>[
          IconButton(
            key: const Key('theme_toggle_button'),
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            onPressed: () => widget.buildState.toggleTheme(isDark),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          PopupMenuButton<String>(
            key: const Key('demo_states_menu'),
            tooltip: 'Options',
            onSelected: (String value) {
              if (value == 'reload') {
                _reload();
              } else if (value == 'error') {
                _reload(simulateError: true);
              } else if (value == 'empty') {
                widget.buildState.clearAllComponents();
              }
            },
            itemBuilder: (BuildContext context) =>
                const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'reload',
                child: Text('Reload from API'),
              ),
              PopupMenuItem<String>(
                value: 'error',
                child: Text('Test Error State'),
              ),
              PopupMenuItem<String>(
                value: 'empty',
                child: Text('Test Empty State'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_part_fab'),
        onPressed: _openCreateForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Part'),
      ),
      body: SafeArea(
        child: FutureBuilder<List<PcComponent>>(
          future: _componentsFuture,
          builder: (
            BuildContext context,
            AsyncSnapshot<List<PcComponent>> snapshot,
          ) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    CircularProgressIndicator(),
                    SizedBox(height: 14.0),
                    Text('Loading PC components from REST API...'),
                  ],
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.cloud_off_rounded,
                        size: 56.0,
                        color: colorScheme.error,
                      ),
                      const SizedBox(height: 12.0),
                      Text(
                        'Could not load components',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6.0),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      FilledButton.icon(
                        key: const Key('retry_button'),
                        onPressed: _reload,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListenableBuilder(
              listenable: widget.buildState,
              builder: (BuildContext context, Widget? child) {
                final List<PcComponent> items =
                    widget.buildState.visibleComponents;
                final ComponentCategory? activeFilter =
                    widget.buildState.selectedCategory;

                return Column(
                  children: <Widget>[
                    SizedBox(
                      height: 54.0,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 8.0,
                        ),
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              key: const Key('filter_all'),
                              label: const Text('All'),
                              selected: activeFilter == null,
                              onSelected: (_) =>
                                  widget.buildState.setCategoryFilter(null),
                            ),
                          ),
                          ...ComponentCategory.values.map(
                            (ComponentCategory category) => Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ChoiceChip(
                                key: Key('filter_${category.name}'),
                                avatar: Icon(category.icon, size: 16.0),
                                label: Text(category.label),
                                selected: activeFilter == category,
                                onSelected: (_) =>
                                    widget.buildState.setCategoryFilter(category),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: items.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(
                                      Icons.inbox_outlined,
                                      size: 56.0,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(height: 12.0),
                                    Text(
                                      'No components yet',
                                      style: textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6.0),
                                    Text(
                                      activeFilter != null
                                          ? 'No parts match the ${activeFilter.label} filter.'
                                          : 'Tap "Add Part" below to add your first PC component or reload from the API.',
                                      textAlign: TextAlign.center,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 16.0),
                                    Wrap(
                                      spacing: 10.0,
                                      runSpacing: 8.0,
                                      alignment: WrapAlignment.center,
                                      children: <Widget>[
                                        if (activeFilter != null)
                                          FilledButton.tonalIcon(
                                            onPressed: () => widget.buildState
                                                .setCategoryFilter(null),
                                            icon: const Icon(
                                              Icons.filter_alt_off_outlined,
                                            ),
                                            label: const Text('Show All'),
                                          ),
                                        OutlinedButton.icon(
                                          onPressed: _reload,
                                          icon:
                                              const Icon(Icons.refresh_rounded),
                                          label: const Text('Reload from API'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: () async => _reload(),
                              child: ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  16.0,
                                  6.0,
                                  16.0,
                                  88.0,
                                ),
                                itemCount: items.length,
                                itemBuilder: (BuildContext context, int index) {
                                  final PcComponent part = items[index];

                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 10.0),
                                    clipBehavior: Clip.antiAlias,
                                    child: ListTile(
                                      onTap: () => _openDetail(part),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 14.0,
                                        vertical: 8.0,
                                      ),
                                      leading: CircleAvatar(
                                        backgroundColor:
                                            colorScheme.primaryContainer,
                                        child: Icon(
                                          part.category.icon,
                                          color: colorScheme.onPrimaryContainer,
                                        ),
                                      ),
                                      title: Text(
                                        part.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${part.category.label} • ${part.specs}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                      trailing: Icon(
                                        Icons.chevron_right_rounded,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}