import 'package:flutter/material.dart';

import 'package:study_budy_exam/features/subjects/domain/entities/subject.dart';

enum SubjectAction { rename, delete }

/// Stitch subject card: color tile with the initial, name, ⋮ menu (AC3, AC4).
class SubjectTile extends StatelessWidget {
  const SubjectTile({
    super.key,
    required this.subject,
    required this.onTap,
    required this.onAction,
  });

  final Subject subject;
  final VoidCallback onTap;
  final ValueChanged<SubjectAction> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(subject.colorValue);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: [
              Container(
                key: const Key('subjectColorTile'),
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  subject.name.isEmpty ? '?' : subject.name[0].toUpperCase(),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  subject.name,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PopupMenuButton<SubjectAction>(
                tooltip: 'Subject options',
                onSelected: onAction,
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: SubjectAction.rename,
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Rename'),
                    ),
                  ),
                  PopupMenuItem(
                    value: SubjectAction.delete,
                    child: ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text('Delete'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
