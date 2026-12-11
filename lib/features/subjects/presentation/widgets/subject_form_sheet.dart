import 'package:flutter/material.dart';

import 'package:study_budy_exam/features/subjects/domain/entities/subject_palette.dart';
import 'package:study_budy_exam/features/subjects/domain/validation/subject_validator.dart';

class SubjectFormResult {
  const SubjectFormResult({required this.name, required this.colorValue});

  final String name;
  final int colorValue;
}

/// Bottom sheet to create a subject (name + color) or rename it (name only).
class SubjectFormSheet extends StatefulWidget {
  const SubjectFormSheet({
    super.key,
    this.initialName = '',
    this.initialColor = SubjectPalette.orange,
    this.isRename = false,
  });

  final String initialName;
  final int initialColor;
  final bool isRename;

  static Future<SubjectFormResult?> show(
    BuildContext context, {
    String initialName = '',
    int initialColor = SubjectPalette.orange,
    bool isRename = false,
  }) {
    return showModalBottomSheet<SubjectFormResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SubjectFormSheet(
        initialName: initialName,
        initialColor: initialColor,
        isRename: isRename,
      ),
    );
  }

  @override
  State<SubjectFormSheet> createState() => _SubjectFormSheetState();
}

class _SubjectFormSheetState extends State<SubjectFormSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initialName,
  );
  late int _color = SubjectPalette.contains(widget.initialColor)
      ? widget.initialColor
      : SubjectPalette.fallback;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context)
        .pop(SubjectFormResult(name: _name.text.trim(), colorValue: _color));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.isRename ? 'Rename subject' : 'New subject',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('subjectNameField'),
            controller: _name,
            autofocus: true,
            maxLength: SubjectValidator.maxNameLength,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Subject name',
              hintText: 'e.g. Linear Algebra',
            ),
          ),
          if (!widget.isRename) ...[
            const SizedBox(height: 8),
            Text('Color', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            _ColorPicker(
              selected: _color,
              onSelected: (color) => setState(() => _color = color),
            ),
          ],
          const SizedBox(height: 24),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _name,
            builder: (context, value, _) => FilledButton(
              key: const Key('subjectSaveButton'),
              onPressed: SubjectValidator.validateName(value.text) == null
                  ? _submit
                  : null,
              child: Text(widget.isRename ? 'Rename' : 'Create subject'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final (index, color) in SubjectPalette.colors.indexed)
          Semantics(
            label: 'Color ${index + 1}',
            selected: color == selected,
            button: true,
            child: InkWell(
              key: Key('subjectColor$index'),
              customBorder: const CircleBorder(),
              onTap: () => onSelected(color),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Color(color),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color == selected
                        ? Theme.of(context).colorScheme.onSurface
                        : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: color == selected
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}
