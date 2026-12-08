import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notice_101/core/theme/app_theme.dart';

/// Shows that a notice has an attachment. Display only: the brief asks for
/// the chip, not a download, so nothing is fetched or opened.
class AttachmentChip extends StatelessWidget {
  const AttachmentChip({required this.link, super.key});

  final String link;

  /// "exam-routine.pdf" from ".../exam-routine.pdf"; the generic label if the
  /// link has no usable file name.
  String get _name {
    final segments = Uri.tryParse(link)?.pathSegments ?? const <String>[];
    final last = segments.where((s) => s.isNotEmpty).lastOrNull;
    return last ?? 'card.attachment'.tr();
  }

  @override
  Widget build(BuildContext context) {
    final name = _name;
    return Semantics(
      label: 'card.attachmentLabel'.tr(args: [name]),
      excludeSemantics: true,
      child: Chip(
        avatar: Icon(
          Icons.attach_file_rounded,
          size: context.spacing.lg,
          color: Theme.of(context).colorScheme.primary,
        ),
        label: Text(name, overflow: TextOverflow.ellipsis),
        backgroundColor: context.appColors.iconTile,
        side: BorderSide.none,
      ),
    );
  }
}
