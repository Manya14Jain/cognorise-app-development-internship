import 'package:flutter/material.dart';

import '../note.dart';

const _thumbnailHeight = 140.0;

/// Decode thumbnails at roughly display size, not the stored resolution.
const _thumbnailDecodeWidthPx = 720;
const _bodyPreviewLines = 3;
const _monthAbbreviations = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// List preview of a note: optional image, title, a few body lines, time.
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.note, required this.onTap});

  final Note note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final image = note.imageBytes;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (image != null)
              Image.memory(
                image,
                height: _thumbnailHeight,
                fit: BoxFit.cover,
                cacheWidth: _thumbnailDecodeWidthPx,
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (note.title.isNotEmpty)
                    Text(note.title, style: theme.textTheme.titleMedium),
                  if (note.body.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      note.body,
                      maxLines: _bodyPreviewLines,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    _formatTimestamp(note.updatedAt),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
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

String _formatTimestamp(DateTime time) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  final month = _monthAbbreviations[time.month - 1];
  return '${time.day} $month ${time.year}, '
      '${twoDigits(time.hour)}:${twoDigits(time.minute)}';
}
