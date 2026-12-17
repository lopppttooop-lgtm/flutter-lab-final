import 'package:flutter/material.dart';

import '../models/pc_component.dart';
import '../state/build_state.dart';
import 'component_form_screen.dart';

class ComponentDetailScreen extends StatefulWidget {
  const ComponentDetailScreen({
    super.key,
    required this.component,
    required this.buildState,
  });

  final PcComponent component;
  final BuildState buildState;

  @override
  State<ComponentDetailScreen> createState() => _ComponentDetailScreenState();
}

class _ComponentDetailScreenState extends State<ComponentDetailScreen> {
  late Future<PcComponent> _detailFuture;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    // Triggers GET /posts/{id} via ComponentRepository.
    _detailFuture = widget.buildState.fetchComponentDetail(widget.component);
  }

  Future<void> _openEdit(PcComponent current) async {
    final bool? updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) => ComponentFormScreen(
          buildState: widget.buildState,
          existingComponent: current,
        ),
      ),
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Component updated successfully.')),
        );
    }
  }

  Future<void> _confirmAndDelete(PcComponent current) async {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(
            Icons.delete_outline_rounded,
            color: colorScheme.error,
            size: 32.0,
          ),
          title: Text(
            'Delete this component?',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to remove "${current.name}" from your PC build?',
          ),
          actions: <Widget>[
            TextButton(
              key: const Key('cancel_delete_part'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('confirm_delete_part'),
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    try {
      await widget.buildState.deleteComponent(current.id);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Delete failed: $error')),
        );
      setState(() {
        _isDeleting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.buildState,
      builder: (BuildContext context, Widget? child) {
        final PcComponent current =
            widget.buildState.findById(widget.component.id) ?? widget.component;

        return Scaffold(
          appBar: AppBar(
            title: Text('Part #${current.id}'),
            actions: <Widget>[
              IconButton(
                key: const Key('detail_edit_part_button'),
                tooltip: 'Edit Component',
                onPressed: _isDeleting ? null : () => _openEdit(current),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: FutureBuilder<PcComponent>(
              future: _detailFuture,
              builder: (
                BuildContext context,
                AsyncSnapshot<PcComponent> snapshot,
              ) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 540.0),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Center(
                                child: CircleAvatar(
                                  radius: 42.0,
                                  backgroundColor: colorScheme.primaryContainer,
                                  child: Icon(
                                    current.category.icon,
                                    size: 42.0,
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16.0),
                              Text(
                                current.name,
                                textAlign: TextAlign.center,
                                style: textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 12.0),
                              Center(
                                child: Chip(
                                  avatar: Icon(
                                    current.category.icon,
                                    size: 18.0,
                                    color: colorScheme.onSecondaryContainer,
                                  ),
                                  label: Text(current.category.label),
                                  backgroundColor:
                                      colorScheme.secondaryContainer,
                                  labelStyle: textTheme.labelLarge?.copyWith(
                                    color: colorScheme.onSecondaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Divider(
                                height: 32.0,
                                color: colorScheme.outlineVariant,
                              ),
                              Text(
                                'Specifications & Notes',
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 8.0),
                              Text(
                                current.specs,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: colorScheme.onSurface,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 28.0),
                              FilledButton.icon(
                                onPressed: _isDeleting
                                    ? null
                                    : () => _openEdit(current),
                                icon: const Icon(Icons.edit_outlined),
                                label: const Text('Edit Component'),
                              ),
                              const SizedBox(height: 12.0),
                              OutlinedButton.icon(
                                key: const Key('detail_delete_part_button'),
                                onPressed: _isDeleting
                                    ? null
                                    : () => _confirmAndDelete(current),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: colorScheme.error,
                                  side: BorderSide(color: colorScheme.error),
                                ),
                                icon: _isDeleting
                                    ? const SizedBox(
                                        width: 18.0,
                                        height: 18.0,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.0,
                                        ),
                                      )
                                    : const Icon(Icons.delete_outline_rounded),
                                label: const Text('Delete Component'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}