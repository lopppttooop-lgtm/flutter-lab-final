import 'package:flutter/material.dart';

import '../models/pc_component.dart';
import '../state/build_state.dart';

class ComponentFormScreen extends StatefulWidget {
  const ComponentFormScreen({
    super.key,
    required this.buildState,
    this.existingComponent,
  });

  final BuildState buildState;
  final PcComponent? existingComponent;

  bool get isEditing => existingComponent != null;

  @override
  State<ComponentFormScreen> createState() => _ComponentFormScreenState();
}

class _ComponentFormScreenState extends State<ComponentFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _specsController;

  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  ComponentCategory _selectedCategory = ComponentCategory.cpu;
  bool _isSubmitting = false;

  String _savedName = '';
  String _savedSpecs = '';

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existingComponent?.name ?? '');
    _specsController =
        TextEditingController(text: widget.existingComponent?.specs ?? '');
    _selectedCategory =
        widget.existingComponent?.category ?? ComponentCategory.cpu;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _specsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final FormState? formState = _formKey.currentState;
    if (formState == null) {
      return;
    }

    if (!formState.validate()) {
      if (_autovalidateMode != AutovalidateMode.onUserInteraction) {
        setState(() {
          _autovalidateMode = AutovalidateMode.onUserInteraction;
        });
      }
      return;
    }

    formState.save();
    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (widget.isEditing) {
        final PcComponent updated = widget.existingComponent!.copyWith(
          name: _savedName,
          specs: _savedSpecs,
          category: _selectedCategory,
        );
        await widget.buildState.updateComponent(updated);
      } else {
        await widget.buildState.addComponent(
          name: _savedName,
          specs: _savedSpecs,
          category: _selectedCategory,
        );
      }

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
          SnackBar(content: Text('Failed to save component: $error')),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Component' : 'Add PC Component'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540.0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _autovalidateMode,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          widget.isEditing
                              ? 'Update Hardware Part'
                              : 'Add Hardware Part to Build',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6.0),
                        Text(
                          'Enter validated specifications to sync with the REST API.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20.0),
                        TextFormField(
                          key: const Key('part_name_field'),
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Component Name',
                            hintText: 'e.g., DDR5 32GB 6400MHz CL30',
                            prefixIcon: Icon(Icons.memory_rounded),
                          ),
                          validator: (String? value) {
                            final String trimmed = value?.trim() ?? '';
                            if (trimmed.isEmpty) {
                              return 'Component name is required.';
                            }
                            if (trimmed.length < 3) {
                              return 'Name must be at least 3 characters.';
                            }
                            return null;
                          },
                          onSaved: (String? value) {
                            _savedName = value?.trim() ?? '';
                          },
                        ),
                        const SizedBox(height: 16.0),
                        DropdownButtonFormField<ComponentCategory>(
                          key: const Key('part_category_dropdown'),
                          initialValue: _selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
                          items: ComponentCategory.values
                              .map((ComponentCategory category) {
                            return DropdownMenuItem<ComponentCategory>(
                              value: category,
                              child: Row(
                                children: <Widget>[
                                  Icon(category.icon, size: 18.0),
                                  const SizedBox(width: 8.0),
                                  Text(category.label),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (ComponentCategory? value) {
                            if (value != null) {
                              setState(() {
                                _selectedCategory = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16.0),
                        TextFormField(
                          key: const Key('part_specs_field'),
                          controller: _specsController,
                          maxLines: 4,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Technical Specifications / Notes',
                            hintText: 'e.g., SK Hynix A-Die, XMP 3.0, Dual Channel',
                            alignLabelWithHint: true,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(bottom: 56.0),
                              child: Icon(Icons.tune_rounded),
                            ),
                          ),
                          validator: (String? value) {
                            final String trimmed = value?.trim() ?? '';
                            if (trimmed.isEmpty) {
                              return 'Specifications are required.';
                            }
                            if (trimmed.length < 10) {
                              return 'Specifications must be at least 10 characters.';
                            }
                            return null;
                          },
                          onSaved: (String? value) {
                            _savedSpecs = value?.trim() ?? '';
                          },
                        ),
                        const SizedBox(height: 24.0),
                        FilledButton.icon(
                          key: const Key('part_submit_button'),
                          onPressed: _isSubmitting ? null : _submit,
                          icon: _isSubmitting
                              ? const SizedBox(
                                  width: 18.0,
                                  height: 18.0,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.0,
                                  ),
                                )
                              : Icon(
                                  widget.isEditing
                                      ? Icons.save_outlined
                                      : Icons.add_rounded,
                                ),
                          label: Text(
                            widget.isEditing ? 'Save Changes' : 'Add Component',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}