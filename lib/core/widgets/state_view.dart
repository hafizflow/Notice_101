import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/app_theme.dart';

/// Centered icon-in-a-circle + title + message (+ optional action), used for
/// the Empty, Caught-up and Error states.
///
/// It is always scrollable (AlwaysScrollableScrollPhysics) and at least as
/// tall as the viewport, so pull-to-refresh works on these states too and
/// large text scrolls instead of overflowing.
class StateView extends StatelessWidget {
  const StateView({
    required this.icon,
    required this.title,
    required this.message,
    this.iconColor,
    this.iconBackground,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color? iconColor;
  final Color? iconBackground;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(spacing.xl),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight - spacing.xl * 2,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: spacing.stateIcon,
                    height: spacing.stateIcon,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: iconBackground ?? context.appColors.iconTile,
                    ),
                    child: Icon(
                      icon,
                      size: spacing.stateIconGlyph,
                      color: iconColor ?? context.appColors.brandIcon,
                    ),
                  ),
                ),
                SizedBox(height: spacing.lg),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                SizedBox(height: spacing.sm),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: context.appColors.mutedText,
                  ),
                ),
                if (action case final action?) ...[
                  SizedBox(height: spacing.lg),
                  action,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
