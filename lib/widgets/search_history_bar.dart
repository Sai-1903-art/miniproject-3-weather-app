import 'package:material_ui/material_ui.dart';

/// Displays recent city search history as interactive chips.
class SearchHistoryBar extends StatelessWidget {
  const SearchHistoryBar({
    super.key,
    required this.history,
    required this.onSelected,
    this.activeCity,
    this.onClear,
  });

  final List<String> history;
  final ValueChanged<String> onSelected;
  final String? activeCity;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Searches',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (onClear != null)
              TextButton(
                onPressed: onClear,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Clear'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: history.map((city) {
            final isActive =
                activeCity != null &&
                activeCity!.toLowerCase() == city.toLowerCase();

            return ActionChip(
              avatar: Icon(
                Icons.history_rounded,
                size: 16,
                color: isActive
                    ? colorScheme.onSecondaryContainer
                    : colorScheme.onSurfaceVariant,
              ),
              label: Text(city),
              backgroundColor: isActive
                  ? colorScheme.secondaryContainer
                  : null,
              side: isActive
                  ? BorderSide(color: colorScheme.secondary)
                  : null,
              onPressed: () => onSelected(city),
            );
          }).toList(),
        ),
      ],
    );
  }
}
