import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/l10n/bangla_digits.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/presentation/controllers/derived_providers.dart';

/// Unread count next to the title. Watches the derived count, so it changes
/// the moment the optimistic state does. Hidden at zero.
class UnreadBadge extends ConsumerWidget {
  const UnreadBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadCountProvider);
    if (count == 0) return const SizedBox.shrink();
    final spacing = context.spacing;
    final scheme = Theme.of(context).colorScheme;
    final language = context.locale.languageCode;
    return Semantics(
      label: localizeDigits(
        'notices.unreadBadge'.tr(args: ['$count']),
        language,
      ),
      liveRegion: true,
      excludeSemantics: true,
      child: Container(
        constraints: BoxConstraints(
          minWidth: spacing.badgeMinSize,
          minHeight: spacing.badgeMinSize,
        ),
        padding: EdgeInsets.symmetric(horizontal: spacing.sm),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: BorderRadius.circular(spacing.radiusLg),
        ),
        child: Text(
          localizeDigits('$count', language),
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
