import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/l10n/bangla_digits.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/presentation/controllers/derived_providers.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/widgets/category_visuals.dart';

/// All / Unread (with count) and one chip per category present, in a
/// wrapping row like the wireframe.
class FilterChipsRow extends ConsumerWidget {
  const FilterChipsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(noticeFilterProvider);
    final notifier = ref.read(noticeFilterProvider.notifier);
    final unread = ref.watch(unreadCountProvider);
    final categories = ref.watch(presentCategoriesProvider);
    final language = context.locale.languageCode;
    final spacing = context.spacing;

    return Semantics(
      container: true,
      label: 'filters.semantics'.tr(),
      child: Padding(
        padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.sm),
        child: Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.xs,
          children: [
            _Chip(
              label: 'filters.all'.tr(),
              selected: filter.readFilter == ReadFilter.all,
              onTap: () => notifier.setReadFilter(ReadFilter.all),
            ),
            _Chip(
              label: unread == 0
                  ? 'filters.unread'.tr()
                  : localizeDigits(
                      'filters.unreadWithCount'.tr(args: ['$unread']),
                      language,
                    ),
              selected: filter.readFilter == ReadFilter.unread,
              onTap: () => notifier.setReadFilter(ReadFilter.unread),
            ),
            for (final category in categories)
              _Chip(
                label: category.label,
                selected: filter.category == category,
                onTap: () => notifier.toggleCategory(category),
              ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      side: BorderSide(color: selected ? scheme.primary : scheme.outline),
    );
  }
}
