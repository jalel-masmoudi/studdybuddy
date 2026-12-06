import 'package:flutter/material.dart';

import '../../domain/entities/subject.dart';

/// Menu action available on a subject tile.
enum SubjectTileAction { rename, delete }

/// Card displaying a subject's color accent, name, and edit/delete menu.
class SubjectTile extends StatelessWidget {
  const SubjectTile({
    super.key,
    required this.subject,
    required this.onTap,
    required this.onAction,
  });

  final Subject subject;
  final VoidCallback onTap;
  final ValueChanged<SubjectTileAction> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subjectColor = Color(subject.colorValue);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 14,
                height: 36,
                decoration: BoxDecoration(
                  color: subjectColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  subject.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PopupMenuButton<SubjectTileAction>(
                onSelected: onAction,
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: SubjectTileAction.rename,
                    child: Text('Rename'),
                  ),
                  PopupMenuItem(
                    value: SubjectTileAction.delete,
                    child: Text('Delete'),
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
